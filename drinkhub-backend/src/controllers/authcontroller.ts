
import { Request, Response } from "express";
import db from "../config/database";
import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import { RowDataPacket, ResultSetHeader } from "mysql2";

interface UserRow extends RowDataPacket {
    id: number;
    name: string;
    email: string;
    password: string;
    role: string;
}

interface RoleRow extends RowDataPacket {
    id: number;
    name: string;
}

const createToken = (user: UserRow): string => {
    const secret = process.env.JWT_SECRET;

    if (!secret) {
        throw new Error("JWT_SECRET belum diatur di file .env");
    }

    return jwt.sign(
        {
            id: user.id,
            name: user.name,
            email: user.email,
            role: user.role
        },
        secret,
        {
            expiresIn: "1d"
        }
    );
};

// REGISTER
export const register = async (
    req: Request,
    res: Response
): Promise<void> => {
    try {
        const { name, email, password } = req.body;

        if (!name || !email || !password) {
            res.status(400).json({
                message: "Nama, email, dan password wajib diisi"
            });
            return;
        }

        const cleanName = String(name).trim();
        const cleanEmail = String(email).trim().toLowerCase();
        const cleanPassword = String(password);

        if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(cleanEmail)) {
            res.status(400).json({
                message: "Format email tidak valid"
            });
            return;
        }

        if (cleanPassword.length < 8) {
            res.status(400).json({
                message: "Password minimal 8 karakter"
            });
            return;
        }

        // Periksa apakah email sudah terdaftar
        const [existingUsers] = await db.query<UserRow[]>(
            "SELECT id FROM users WHERE email = ?",
            [cleanEmail]
        );

        if (existingUsers.length > 0) {
            res.status(409).json({
                message: "Email sudah terdaftar"
            });
            return;
        }

        // Tentukan role berdasarkan bagian sebelum @
        const emailUsername = cleanEmail.split("@")[0];

        const roleName = emailUsername.includes("admin")
            ? "admin"
            : "user";

        // Ambil ID role dari tabel roles
        const [roleRows] = await db.query<RoleRow[]>(
            "SELECT id, name FROM roles WHERE name = ?",
            [roleName]
        );

        if (roleRows.length === 0) {
            res.status(500).json({
                message: "Role tidak ditemukan di database"
            });
            return;
        }

        const roleId = roleRows[0].id;

        // Hash password menggunakan bcrypt
        const hashedPassword = await bcrypt.hash(cleanPassword, 10);

        // Simpan akun ke tabel users
        const [result] = await db.query<ResultSetHeader>(
            `INSERT INTO users
            (role_id, name, email, password)
            VALUES (?, ?, ?, ?)`,
            [roleId, cleanName, cleanEmail, hashedPassword]
        );

        // Buat data user untuk token
        const newUser: UserRow = {
            id: result.insertId,
            name: cleanName,
            email: cleanEmail,
            password: hashedPassword,
            role: roleName
        } as UserRow;

        const token = createToken(newUser);

        res.status(201).json({
            message: "Registrasi berhasil",
            token,
            user: {
                id: newUser.id,
                name: newUser.name,
                email: newUser.email,
                role: newUser.role
            }
        });

    } catch (error) {
        console.error("Register error:", error);

        const dbError = error as { code?: string };

        if (dbError.code === "ER_DUP_ENTRY") {
            res.status(409).json({
                message: "Email sudah terdaftar"
            });
            return;
        }

        res.status(500).json({
            message: "Terjadi kesalahan pada server"
        });
    }
};

// LOGIN
export const login = async (
    req: Request,
    res: Response
): Promise<void> => {
    try {
        const { email, password } = req.body;

        if (!email || !password) {
            res.status(400).json({
                message: "Email dan password wajib diisi"
            });
            return;
        }

        const cleanEmail = String(email).trim().toLowerCase();

        const [rows] = await db.query<UserRow[]>(
            `SELECT users.id, users.name, users.email,
                    users.password, roles.name AS role
             FROM users
             JOIN roles ON users.role_id = roles.id
             WHERE users.email = ?`,
            [cleanEmail]
        );

        if (rows.length === 0) {
            res.status(401).json({
                message: "Email atau password salah"
            });
            return;
        }

        const user = rows[0];

        const passwordMatch = await bcrypt.compare(
            String(password),
            user.password
        );

        if (!passwordMatch) {
            res.status(401).json({
                message: "Email atau password salah"
            });
            return;
        }

        const token = createToken(user);

        res.status(200).json({
            message: "Login berhasil",
            token,
            user: {
                id: user.id,
                name: user.name,
                email: user.email,
                role: user.role
            }
        });

    } catch (error) {
        console.error("Login error:", error);

        res.status(500).json({
            message: "Terjadi kesalahan pada server"
        });
    }
};

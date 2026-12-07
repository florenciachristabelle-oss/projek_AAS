import { Response } from "express";
import db from "../config/database";
import { AuthRequest } from "../middlewares/authmiddleware";
import { RowDataPacket } from "mysql2";

export const getProfile = async (
    req: AuthRequest,
    res: Response
): Promise<void> => {
    try {
        const [rows] = await db.query<RowDataPacket[]>(
            `SELECT
                users.id,
                users.name,
                users.email,
                roles.name AS role,
                users.created_at
             FROM users
             JOIN roles ON users.role_id = roles.id
             WHERE users.id = ?`,
            [req.user!.id]
        );

        if (rows.length === 0) {
            res.status(404).json({
                message: "Pengguna tidak ditemukan"
            });
            return;
        }

        res.json({
            message: "Berhasil mengambil profil",
            data: rows[0]
        });
    } catch (error) {
        console.error(error);

        res.status(500).json({
            message: "Gagal mengambil profil"
        });
    }
};
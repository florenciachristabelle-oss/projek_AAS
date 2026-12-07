import { Request, Response } from "express";
import db from "../config/database";
import { ResultSetHeader, RowDataPacket } from "mysql2";

export const getCategories = async (
    _req: Request,
    res: Response
): Promise<void> => {
    try {
        const [rows] = await db.query<RowDataPacket[]>(
            "SELECT * FROM categories ORDER BY id DESC"
        );

        res.json({
            message: "Berhasil mengambil kategori",
            data: rows
        });
    } catch (error) {
        console.error(error);

        res.status(500).json({
            message: "Gagal mengambil kategori"
        });
    }
};

export const createCategory = async (
    req: Request,
    res: Response
): Promise<void> => {
    try {
        const { name, description } = req.body;

        if (!name) {
            res.status(400).json({
                message: "Nama kategori wajib diisi"
            });
            return;
        }

        const [result] = await db.query<ResultSetHeader>(
            `INSERT INTO categories (name, description)
             VALUES (?, ?)`,
            [name, description || null]
        );

        res.status(201).json({
            message: "Kategori berhasil ditambahkan",
            data: {
                id: result.insertId,
                name,
                description: description || null
            }
        });
    } catch (error) {
        console.error(error);

        res.status(500).json({
            message: "Gagal menambahkan kategori"
        });
    }
};

export const updateCategory = async (
    req: Request,
    res: Response
): Promise<void> => {
    try {
        const { id } = req.params;
        const { name, description } = req.body;

        if (!name) {
            res.status(400).json({
                message: "Nama kategori wajib diisi"
            });
            return;
        }

        const [result] = await db.query<ResultSetHeader>(
            `UPDATE categories
             SET name = ?, description = ?
             WHERE id = ?`,
            [name, description || null, id]
        );

        if (result.affectedRows === 0) {
            res.status(404).json({
                message: "Kategori tidak ditemukan"
            });
            return;
        }

        res.json({
            message: "Kategori berhasil diperbarui"
        });
    } catch (error) {
        console.error(error);

        res.status(500).json({
            message: "Gagal memperbarui kategori"
        });
    }
};

export const deleteCategory = async (
    req: Request,
    res: Response
): Promise<void> => {
    try {
        const { id } = req.params;

        const [result] = await db.query<ResultSetHeader>(
            "DELETE FROM categories WHERE id = ?",
            [id]
        );

        if (result.affectedRows === 0) {
            res.status(404).json({
                message: "Kategori tidak ditemukan"
            });
            return;
        }

        res.json({
            message: "Kategori berhasil dihapus"
        });
    } catch (error) {
        console.error(error);

        res.status(500).json({
            message: "Gagal menghapus kategori"
        });
    }
};
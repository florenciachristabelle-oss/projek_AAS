import { Response } from "express";
import db from "../config/database";
import { AuthRequest } from "../middlewares/authmiddleware";
import { ResultSetHeader, RowDataPacket } from "mysql2";

export const getCart = async (
    req: AuthRequest,
    res: Response
): Promise<void> => {
    try {
        const [rows] = await db.query<RowDataPacket[]>(
            `SELECT
                carts.id,
                carts.user_id,
                carts.product_id,
                carts.quantity,
                products.name,
                products.price,
                products.stock,
                products.image_url,
                (products.price * carts.quantity) AS subtotal
             FROM carts
             JOIN products ON carts.product_id = products.id
             WHERE carts.user_id = ?
             ORDER BY carts.id DESC`,
            [req.user!.id]
        );

        res.json({
            message: "Berhasil mengambil keranjang",
            data: rows
        });
    } catch (error) {
        console.error(error);

        res.status(500).json({
            message: "Gagal mengambil keranjang"
        });
    }
};

export const addToCart = async (
    req: AuthRequest,
    res: Response
): Promise<void> => {
    try {
        const { product_id, quantity } = req.body;
        const amount = Number(quantity ?? 1);

        if (!product_id || !Number.isInteger(amount) || amount < 1) {
            res.status(400).json({
                message: "Produk dan jumlah yang valid wajib diisi"
            });
            return;
        }

        const [products] = await db.query<RowDataPacket[]>(
            "SELECT id, stock FROM products WHERE id = ?",
            [product_id]
        );

        if (products.length === 0) {
            res.status(404).json({
                message: "Produk tidak ditemukan"
            });
            return;
        }

        const [existing] = await db.query<RowDataPacket[]>(
            `SELECT id, quantity FROM carts
             WHERE user_id = ? AND product_id = ?`,
            [req.user!.id, product_id]
        );

        const newQuantity = existing.length > 0
            ? Number(existing[0].quantity) + amount
            : amount;

        if (newQuantity > Number(products[0].stock)) {
            res.status(400).json({
                message: "Jumlah produk melebihi stok yang tersedia"
            });
            return;
        }

        await db.query(
            `INSERT INTO carts (user_id, product_id, quantity)
             VALUES (?, ?, ?)
             ON DUPLICATE KEY UPDATE
             quantity = quantity + VALUES(quantity)`,
            [req.user!.id, product_id, amount]
        );

        res.status(201).json({
            message: "Produk berhasil ditambahkan ke keranjang"
        });
    } catch (error) {
        console.error(error);

        res.status(500).json({
            message: "Gagal menambahkan produk ke keranjang"
        });
    }
};

export const updateCart = async (
    req: AuthRequest,
    res: Response
): Promise<void> => {
    try {
        const { id } = req.params;
        const quantity = Number(req.body.quantity);

        if (!Number.isInteger(quantity) || quantity < 1) {
            res.status(400).json({
                message: "Jumlah harus minimal 1"
            });
            return;
        }

        const [rows] = await db.query<RowDataPacket[]>(
            `SELECT carts.id, products.stock
             FROM carts
             JOIN products ON carts.product_id = products.id
             WHERE carts.id = ? AND carts.user_id = ?`,
            [id, req.user!.id]
        );

        if (rows.length === 0) {
            res.status(404).json({
                message: "Item keranjang tidak ditemukan"
            });
            return;
        }

        if (quantity > Number(rows[0].stock)) {
            res.status(400).json({
                message: "Jumlah melebihi stok produk"
            });
            return;
        }

        await db.query(
            `UPDATE carts SET quantity = ?
             WHERE id = ? AND user_id = ?`,
            [quantity, id, req.user!.id]
        );

        res.json({
            message: "Jumlah keranjang berhasil diperbarui"
        });
    } catch (error) {
        console.error(error);

        res.status(500).json({
            message: "Gagal memperbarui keranjang"
        });
    }
};

export const deleteCart = async (
    req: AuthRequest,
    res: Response
): Promise<void> => {
    try {
        const { id } = req.params;

        const [result] = await db.query<ResultSetHeader>(
            "DELETE FROM carts WHERE id = ? AND user_id = ?",
            [id, req.user!.id]
        );

        if (result.affectedRows === 0) {
            res.status(404).json({
                message: "Item keranjang tidak ditemukan"
            });
            return;
        }

        res.json({
            message: "Produk berhasil dihapus dari keranjang"
        });
    } catch (error) {
        console.error(error);

        res.status(500).json({
            message: "Gagal menghapus produk dari keranjang"
        });
    }
};
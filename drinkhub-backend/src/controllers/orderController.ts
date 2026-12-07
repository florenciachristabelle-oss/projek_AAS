
import { Response } from "express";
import { ResultSetHeader, RowDataPacket } from "mysql2";
import { randomBytes } from "crypto";
import db from "../config/database";
import { AuthRequest } from "../middlewares/authmiddleware";

export const checkout = async (
    req: AuthRequest,
    res: Response
): Promise<void> => {
    const connection = await db.getConnection();

    try {
        const userId = req.user!.id;

        await connection.beginTransaction();

        const [cartRows] = await connection.query<RowDataPacket[]>(
            `SELECT
                carts.product_id,
                carts.quantity,
                products.name,
                products.price,
                products.stock
             FROM carts
             JOIN products ON carts.product_id = products.id
             WHERE carts.user_id = ?
             FOR UPDATE`,
            [userId]
        );

        if (cartRows.length === 0) {
            await connection.rollback();

            res.status(400).json({
                message: "Keranjang masih kosong"
            });
            return;
        }

        let total = 0;

        for (const item of cartRows) {
            const quantity = Number(item.quantity);
            const stock = Number(item.stock);
            const price = Number(item.price);

            if (quantity < 1 || quantity > stock) {
                await connection.rollback();

                res.status(400).json({
                    message: `Stok ${item.name} tidak mencukupi`
                });
                return;
            }

            total += price * quantity;
        }

        const now = new Date();
        const dateCode = [
            now.getFullYear(),
            String(now.getMonth() + 1).padStart(2, "0"),
            String(now.getDate()).padStart(2, "0")
        ].join("");

        const orderCode =
            `MS-${dateCode}-${randomBytes(3).toString("hex").toUpperCase()}`;

        const [orderResult] = await connection.query<ResultSetHeader>(
            `INSERT INTO orders (order_code, user_id, total, status)
             VALUES (?, ?, ?, ?)`,
            [orderCode, userId, total, "Diproses"]
        );

        const orderId = orderResult.insertId;

        for (const item of cartRows) {
            const quantity = Number(item.quantity);
            const price = Number(item.price);
            const subtotal = price * quantity;

            await connection.query(
                `INSERT INTO order_items
                 (order_id, product_id, product_name, price, quantity, subtotal)
                 VALUES (?, ?, ?, ?, ?, ?)`,
                [
                    orderId,
                    item.product_id,
                    item.name,
                    price,
                    quantity,
                    subtotal
                ]
            );

            await connection.query(
                `UPDATE products
                 SET stock = stock - ?
                 WHERE id = ? AND stock >= ?`,
                [quantity, item.product_id, quantity]
            );
        }

        await connection.query(
            "DELETE FROM carts WHERE user_id = ?",
            [userId]
        );

        await connection.commit();

        res.status(201).json({
            message: "Checkout berhasil",
            data: {
                id: orderId,
                code: orderCode,
                total,
                status: "Diproses"
            }
        });
    } catch (error) {
        await connection.rollback();

        console.error(error);

        res.status(500).json({
            message: "Checkout gagal"
        });
    } finally {
        connection.release();
    }
};

export const getOrders = async (
    req: AuthRequest,
    res: Response
): Promise<void> => {
    try {
        const userId = req.user!.id;
        const role = String(req.user!.role).toLowerCase();

        let query = `
            SELECT
                orders.id,
                orders.order_code AS code,
                orders.user_id,
                users.name AS customer_name,
                users.email AS customer_email,
                orders.total,
                orders.status,
                orders.created_at
            FROM orders
            JOIN users ON orders.user_id = users.id
        `;

        const params: number[] = [];

        if (role !== "admin") {
            query += " WHERE orders.user_id = ?";
            params.push(userId);
        }

        query += " ORDER BY orders.created_at DESC";

        const [orders] = await db.query<RowDataPacket[]>(
            query,
            params
        );

        const result = [];

        for (const order of orders) {
            const [items] = await db.query<RowDataPacket[]>(
                `SELECT
                    product_name AS name,
                    price,
                    quantity AS qty,
                    subtotal
                 FROM order_items
                 WHERE order_id = ?`,
                [order.id]
            );

            result.push({
                id: order.id,
                code: order.code,
                user_id: order.user_id,
                customer_name: order.customer_name,
                customer_email: order.customer_email,
                total: order.total,
                status: order.status,
                date: order.created_at,
                items
            });
        }

        res.json({
            message: "Berhasil mengambil riwayat pesanan",
            data: result
        });
    } catch (error) {
        console.error(error);

        res.status(500).json({
            message: "Gagal mengambil riwayat pesanan"
        });
    }
};

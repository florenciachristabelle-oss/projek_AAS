import { Response } from "express";
import db from "../config/database";
import cloudinary from "../config/cloudinary";
import { AuthRequest } from "../middlewares/authmiddleware";
import { ResultSetHeader, RowDataPacket } from "mysql2";
import { UploadApiResponse } from "cloudinary";

const uploadToCloudinary = (
    buffer: Buffer
): Promise<UploadApiResponse> => {
    return new Promise((resolve, reject) => {
        const stream = cloudinary.uploader.upload_stream(
            {
                folder: "umkm_kritikastore/products",
                resource_type: "image"
            },
            (error, result) => {
                if (error || !result) {
                    reject(error || new Error("Upload gagal"));
                    return;
                }

                resolve(result);
            }
        );

        stream.end(buffer);
    });
};

export const getProducts = async (
    _req: AuthRequest,
    res: Response
): Promise<void> => {
    try {
        const [rows] = await db.query<RowDataPacket[]>(
            `SELECT
                products.*,
                categories.name AS category_name,
                users.name AS creator_name
             FROM products
             JOIN categories ON products.category_id = categories.id
             JOIN users ON products.created_by = users.id
             ORDER BY products.id DESC`
        );

        res.json({
            message: "Berhasil mengambil data produk",
            data: rows
        });
    } catch (error) {
        console.error(error);

        res.status(500).json({
            message: "Gagal mengambil data produk"
        });
    }
};

export const getProductById = async (
    req: AuthRequest,
    res: Response
): Promise<void> => {
    try {
        const { id } = req.params;

        const [rows] = await db.query<RowDataPacket[]>(
            `SELECT
                products.*,
                categories.name AS category_name,
                users.name AS creator_name
             FROM products
             JOIN categories ON products.category_id = categories.id
             JOIN users ON products.created_by = users.id
             WHERE products.id = ?`,
            [id]
        );

        if (rows.length === 0) {
            res.status(404).json({
                message: "Produk tidak ditemukan"
            });
            return;
        }

        res.json({
            message: "Berhasil mengambil detail produk",
            data: rows[0]
        });
    } catch (error) {
        console.error(error);

        res.status(500).json({
            message: "Gagal mengambil detail produk"
        });
    }
};

export const createProduct = async (
    req: AuthRequest,
    res: Response
): Promise<void> => {
    try {
        const { category_id, name, price, stock } = req.body;
        const description = req.body.description || null;

        if (!category_id || !name || price === undefined || stock === undefined) {
            res.status(400).json({
                message: "Kategori, nama, harga, dan stok wajib diisi"
            });
            return;
        }

        if (
            !Number.isInteger(Number(price)) ||
            !Number.isInteger(Number(stock)) ||
            Number(price) < 0 ||
            Number(stock) < 0
        ) {
            res.status(400).json({
                message: "Harga dan stok harus berupa bilangan bulat positif atau nol"
            });
            return;
        }

        if (!req.file) {
            res.status(400).json({
                message: "Gambar produk wajib diunggah"
            });
            return;
        }

        const uploaded = await uploadToCloudinary(req.file.buffer);

        const [result] = await db.query<ResultSetHeader>(
            `INSERT INTO products
                (category_id, created_by, name, price, stock,
                 image_url, image_public_id)
             VALUES (?, ?, ?, ?, ?, ?, ?)`,
            [
                category_id,
                req.user!.id,
                name,
                Number(price),
                Number(stock),
                uploaded.secure_url,
                uploaded.public_id
            ]
        );

        res.status(201).json({
            message: "Produk berhasil ditambahkan",
            data: {
                id: result.insertId,
                category_id: Number(category_id),
                created_by: req.user!.id,
                name,
                description,
                price: Number(price),
                stock: Number(stock),
                image_url: uploaded.secure_url,
                image_public_id: uploaded.public_id
            }
        });
    } catch (error) {
        console.error(error);

        res.status(500).json({
            message: "Gagal menambahkan produk"
        });
    }
};

export const updateProduct = async (
    req: AuthRequest,
    res: Response
): Promise<void> => {
    try {
        const { id } = req.params;
        const { category_id, name, price, stock } = req.body;
        const description = req.body.description || null;

        const [rows] = await db.query<RowDataPacket[]>(
            "SELECT * FROM products WHERE id = ?",
            [id]
        );

        if (rows.length === 0) {
            res.status(404).json({
                message: "Produk tidak ditemukan"
            });
            return;
        }

        const oldProduct = rows[0];

        const newCategory = category_id ?? oldProduct.category_id;
        const newName = name ?? oldProduct.name;
        const newPrice = price === undefined
            ? oldProduct.price
            : Number(price);
        const newStock = stock === undefined
            ? oldProduct.stock
            : Number(stock);

        if (
            !Number.isInteger(newPrice) ||
            !Number.isInteger(newStock) ||
            newPrice < 0 ||
            newStock < 0
        ) {
            res.status(400).json({
                message: "Harga dan stok harus berupa bilangan bulat positif atau nol"
            });
            return;
        }

        let imageUrl = oldProduct.image_url;
        let imagePublicId = oldProduct.image_public_id;
        let newUploadedImage: UploadApiResponse | null = null;

        if (req.file) {
            newUploadedImage = await uploadToCloudinary(req.file.buffer);
            imageUrl = newUploadedImage.secure_url;
            imagePublicId = newUploadedImage.public_id;
        }

        await db.query(
            `UPDATE products SET
                category_id = ?,
                name = ?,
                price = ?,
                stock = ?,
                image_url = ?,
                image_public_id = ?
             WHERE id = ?`,
            [
                newCategory,
                newName,
                newPrice,
                newStock,
                imageUrl,
                imagePublicId,
                id
            ]
        );

        if (newUploadedImage && oldProduct.image_public_id) {
            try {
                await cloudinary.uploader.destroy(
                    oldProduct.image_public_id
                );
            } catch (imageError) {
                console.error("Gagal menghapus gambar lama:", imageError);
            }
        }

        res.json({
            message: "Produk berhasil diperbarui",
            data: {
                id: Number(id),
                category_id: newCategory,
                name: newName,
                price: newPrice,
                stock: newStock,
                image_url: imageUrl,
                image_public_id: imagePublicId
            }
        });
    } catch (error) {
        console.error(error);

        res.status(500).json({
            message: "Gagal memperbarui produk"
        });
    }
};

export const deleteProduct = async (
    req: AuthRequest,
    res: Response
): Promise<void> => {
    try {
        const { id } = req.params;

        const [rows] = await db.query<RowDataPacket[]>(
            "SELECT image_public_id FROM products WHERE id = ?",
            [id]
        );

        if (rows.length === 0) {
            res.status(404).json({
                message: "Produk tidak ditemukan"
            });
            return;
        }

        await db.query(
            "DELETE FROM products WHERE id = ?",
            [id]
        );

        if (rows[0].image_public_id) {
            try {
                await cloudinary.uploader.destroy(
                    rows[0].image_public_id
                );
            } catch (imageError) {
                console.error("Gagal menghapus gambar Cloudinary:", imageError);
            }
        }

        res.json({
            message: "Produk berhasil dihapus"
        });
    } catch (error) {
        console.error(error);

        res.status(500).json({
            message: "Gagal menghapus produk"
        });
    }
};
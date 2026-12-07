import dotenv from "dotenv";
dotenv.config();

import app from "./app";
import db from "./config/database";

const PORT = process.env.PORT || 5000;

const startServer = async () => {
    try {
        const connection = await db.getConnection();

        console.log("Database MySQL berhasil terhubung");

        connection.release();

        app.listen(PORT, () => {
            console.log(`Server berjalan di http://localhost:${PORT}`);
        });
    } catch (error) {
        console.error("Gagal menghubungkan database:", error);
        process.exit(1);
    }
};

startServer();
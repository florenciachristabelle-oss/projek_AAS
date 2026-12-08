import mysql from "mysql2/promise";
import dotenv from "dotenv";

dotenv.config();

const isCloudDB = process.env.DB_HOST && !["localhost", "127.0.0.1"].includes(process.env.DB_HOST);

const db = mysql.createPool({
    host: process.env.DB_HOST,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME,
    port: Number(process.env.DB_PORT) || 3306,
    ssl: isCloudDB ? { rejectUnauthorized: false } : undefined,
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0
});

export default db;
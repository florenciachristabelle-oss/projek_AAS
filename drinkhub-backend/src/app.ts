
import express, {
    Request,
    Response,
    NextFunction
} from "express";

import cors from "cors";

import authRoutes from "./routes/authroutes";
import productRoutes from "./routes/productRoutes";
import categoryRoutes from "./routes/categoryRoutes";
import cartRoutes from "./routes/cartRoutes";
import userRoutes from "./routes/userRoutes";
import orderRoutes from "./routes/orderRoutes";

const app = express();

app.use(cors());

app.use(express.json());

app.use(express.urlencoded({
    extended: true
}));

app.get("/", (_req: Request, res: Response) => {
    res.json({
        message: "API UMKM Kritikastore berhasil dijalankan"
    });
});

app.use("/api/auth", authRoutes);

app.use("/api/products", productRoutes);

app.use("/api/categories", categoryRoutes);

app.use("/api/carts", cartRoutes);

app.use("/api/users", userRoutes);

app.use("/api/orders", orderRoutes);

app.use(
    (
        error: Error,
        _req: Request,
        res: Response,
        _next: NextFunction
    ) => {
        console.error(error);

        res.status(400).json({
            message: error.message || "Terjadi kesalahan"
        });
    }
);

export default app;

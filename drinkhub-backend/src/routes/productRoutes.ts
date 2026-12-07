
import { Router } from "express";
import {
    getProducts,
    getProductById,
    createProduct,
    updateProduct,
    deleteProduct
} from "../controllers/productController";

import { authMiddleware } from "../middlewares/authmiddleware";
import { roleMiddleware } from "../middlewares/roleMiddleware";
import uploadMiddleware from "../middlewares/uploadMiddleware";

const router = Router();

router.use(authMiddleware);

router.get("/", getProducts);
router.get("/:id", getProductById);

router.post(
    "/",
    roleMiddleware("admin"),
    uploadMiddleware.single("image"),
    createProduct
);

router.put(
    "/:id",
    roleMiddleware("admin"),
    uploadMiddleware.single("image"),
    updateProduct
);

router.delete(
    "/:id",
    roleMiddleware("admin"),
    deleteProduct
);

export default router;

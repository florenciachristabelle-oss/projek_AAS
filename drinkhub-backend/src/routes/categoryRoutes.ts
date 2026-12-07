import { Router } from "express";

import {
    getCategories,
    createCategory,
    updateCategory,
    deleteCategory
} from "../controllers/categoryController";

import { authMiddleware } from "../middlewares/authmiddleware";
import { roleMiddleware } from "../middlewares/roleMiddleware";

const router = Router();

router.use(authMiddleware);

router.get("/", getCategories);

router.post(
    "/",
    roleMiddleware("admin"),
    createCategory
);

router.put(
    "/:id",
    roleMiddleware("admin"),
    updateCategory
);

router.delete(
    "/:id",
    roleMiddleware("admin"),
    deleteCategory
);

export default router;
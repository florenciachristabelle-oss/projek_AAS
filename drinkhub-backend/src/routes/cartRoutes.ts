import { Router } from "express";

import {
    getCart,
    addToCart,
    updateCart,
    deleteCart
} from "../controllers/cartController";

import { authMiddleware } from "../middlewares/authmiddleware";
import { roleMiddleware } from "../middlewares/roleMiddleware";

const router = Router();

router.use(authMiddleware);
router.use(roleMiddleware("user"));

router.get("/", getCart);
router.post("/", addToCart);
router.put("/:id", updateCart);
router.delete("/:id", deleteCart);

export default router;
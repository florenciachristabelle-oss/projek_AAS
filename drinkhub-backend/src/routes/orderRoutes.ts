
import { Router } from "express";

import {
    checkout,
    getOrders
} from "../controllers/orderController";

import { authMiddleware } from "../middlewares/authmiddleware";
import { roleMiddleware } from "../middlewares/roleMiddleware";

const router = Router();

router.use(authMiddleware);

router.get("/", getOrders);

router.post(
    "/checkout",
    roleMiddleware("user"),
    checkout
);

export default router;

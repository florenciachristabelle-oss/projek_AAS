import { Router } from "express";

import { getProfile } from "../controllers/userController";
import { authMiddleware } from "../middlewares/authmiddleware";

const router = Router();

router.use(authMiddleware);

router.get("/profile", getProfile);

export default router;
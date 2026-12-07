import { Response, NextFunction } from "express";
import { AuthRequest } from "./authmiddleware";

export const roleMiddleware = (...allowedRoles: string[]) => {
    return (
        req: AuthRequest,
        res: Response,
        next: NextFunction
    ): void => {
        if (!req.user) {
            res.status(401).json({
                message: "Silakan login terlebih dahulu"
            });
            return;
        }

        if (!allowedRoles.includes(req.user.role)) {
            res.status(403).json({
                message: "Kamu tidak memiliki akses"
            });
            return;
        }

        next();
    };
};
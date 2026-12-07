import multer from "multer";

const storage = multer.memoryStorage();

const uploadMiddleware = multer({
    storage,
    limits: {
        fileSize: 5 * 1024 * 1024
    },
    fileFilter: (_req, file, cb) => {
        const allowedTypes = [
            "image/jpeg",
            "image/png",
            "image/webp"
        ];

        if (allowedTypes.includes(file.mimetype)) {
            cb(null, true);
        } else {
            cb(new Error("Format gambar harus JPG, PNG, atau WEBP"));
        }
    }
});

export default uploadMiddleware;
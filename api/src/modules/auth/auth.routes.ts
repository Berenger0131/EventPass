import { Router } from 'express';
import multer from 'multer';
import path from 'node:path';
import crypto from 'node:crypto';
import fs from 'node:fs';
import { authController } from './auth.controller.js';
import { validate } from '../../middleware/validate.middleware.js';
import { requireAuth } from '../../middleware/auth.middleware.js';
import { authRateLimiter } from '../../middleware/rateLimiter.middleware.js';
import {
  registerSchema,
  loginSchema,
  refreshSchema,
  logoutSchema,
  googleAuthSchema,
  forgotPasswordSchema,
  resetPasswordSchema,
  verifyEmailSchema,
  resendVerificationSchema,
  updateProfileSchema,
  changePasswordSchema,
} from './auth.schemas.js';

const router = Router();
const uploadDirectory = path.resolve(process.cwd(), 'uploads');
fs.mkdirSync(uploadDirectory, { recursive: true });

const avatarUpload = multer({
  storage: multer.diskStorage({
    destination: (_req, _file, callback) => callback(null, uploadDirectory),
    filename: (_req, file, callback) => {
      const originalExtension = path.extname(file.originalname).toLowerCase();
      const extension = ['.jpg', '.jpeg', '.png', '.webp'].includes(originalExtension)
        ? originalExtension
        : '.jpg';
      callback(null, `avatar-${crypto.randomBytes(18).toString('hex')}${extension}`);
    },
  }),
  limits: { fileSize: 10 * 1024 * 1024 },
  fileFilter: (_req, file, callback) => {
    const originalExtension = path.extname(file.originalname).toLowerCase();
    const allowedMimes = ['image/jpeg', 'image/png', 'image/webp', 'image/jpg', 'application/octet-stream'];
    const allowedExts = ['.jpg', '.jpeg', '.png', '.webp'];
    if (allowedMimes.includes(file.mimetype) || allowedExts.includes(originalExtension)) {
      callback(null, true);
    } else {
      callback(new multer.MulterError('LIMIT_UNEXPECTED_FILE', file.fieldname));
    }
  },
});

router.post(
  '/register',
  authRateLimiter,
  validate({ body: registerSchema }),
  authController.register
);

router.post(
  '/login',
  authRateLimiter,
  validate({ body: loginSchema }),
  authController.login
);

router.post(
  '/google',
  authRateLimiter,
  validate({ body: googleAuthSchema }),
  authController.googleAuth
);

router.post(
  '/forgot-password',
  authRateLimiter,
  validate({ body: forgotPasswordSchema }),
  authController.forgotPassword
);

router.post(
  '/reset-password',
  authRateLimiter,
  validate({ body: resetPasswordSchema }),
  authController.resetPassword
);

router.post(
  '/verify-email',
  authRateLimiter,
  validate({ body: verifyEmailSchema }),
  authController.verifyEmail
);

router.post(
  '/resend-verification',
  authRateLimiter,
  validate({ body: resendVerificationSchema }),
  authController.resendVerification
);

router.put(
  '/profile',
  requireAuth,
  validate({ body: updateProfileSchema }),
  authController.updateProfile
);

router.post(
  '/change-password',
  requireAuth,
  validate({ body: changePasswordSchema }),
  authController.changePassword
);

router.post(
  '/avatar',
  requireAuth,
  (req, res, next) => {
    avatarUpload.single('image')(req, res, (err) => {
      if (err) return next(err);
      next();
    });
  },
  authController.uploadAvatar
);

router.delete('/avatar', requireAuth, authController.deleteAvatar);

router.post(
  '/refresh',
  authRateLimiter,
  validate({ body: refreshSchema }),
  authController.refresh
);

router.post(
  '/logout',
  requireAuth,
  validate({ body: logoutSchema }),
  authController.logout
);

router.get('/me', requireAuth, authController.me);

export default router;

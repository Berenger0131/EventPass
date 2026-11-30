import { Request, Response, NextFunction } from 'express';
import path from 'node:path';
import fs from 'node:fs';
import crypto from 'node:crypto';
import { authService } from './auth.service.js';
import {
  RegisterInput,
  LoginInput,
  RefreshInput,
  LogoutInput,
  GoogleAuthInput,
  ForgotPasswordInput,
  ResetPasswordInput,
  VerifyEmailInput,
  ResendVerificationInput,
  UpdateProfileInput,
  ChangePasswordInput,
} from './auth.schemas.js';
import { UnauthorizedError, BadRequestError } from '../../utils/errors.js';

export class AuthController {
  async register(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const result = await authService.register(req.body as RegisterInput);
      res.status(201).json(result);
    } catch (error) {
      next(error);
    }
  }

  async login(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const result = await authService.login(req.body as LoginInput);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  async googleAuth(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const result = await authService.googleAuth(req.body as GoogleAuthInput);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  async forgotPassword(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { email } = req.body as ForgotPasswordInput;
      const result = await authService.forgotPassword(email);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  async resetPassword(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { token, newPassword } = req.body as ResetPasswordInput;
      const result = await authService.resetPassword(token, newPassword);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  async verifyEmail(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { token } = req.body as VerifyEmailInput;
      const result = await authService.verifyEmail(token);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  async resendVerification(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { email } = req.body as ResendVerificationInput;
      const result = await authService.resendVerification(email);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  async updateProfile(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) {
        throw new UnauthorizedError();
      }
      const user = await authService.updateProfile(req.user.userId, req.body as UpdateProfileInput);
      res.status(200).json({ user, message: 'Profil mis à jour avec succès.' });
    } catch (error) {
      next(error);
    }
  }

  async changePassword(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) {
        throw new UnauthorizedError();
      }
      const result = await authService.changePassword(req.user.userId, req.body as ChangePasswordInput);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  async refresh(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const { refreshToken } = req.body as RefreshInput;
      const result = await authService.refresh(refreshToken);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  async logout(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) {
        throw new UnauthorizedError();
      }
      const { refreshToken } = req.body as LogoutInput;
      await authService.logout(req.user.userId, refreshToken);
      res.status(200).json({ message: 'Logged out successfully. Session revoked.' });
    } catch (error) {
      next(error);
    }
  }

  async me(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) {
        throw new UnauthorizedError();
      }
      const user = await authService.getCurrentUser(req.user.userId);
      res.status(200).json({ user });
    } catch (error) {
      next(error);
    }
  }

  async uploadAvatar(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      if (req.file) {
        const user = await authService.updateAvatar(req.user.userId, req.file.filename);
        res.status(200).json({ user, message: 'Photo de profil enregistrée.' });
        return;
      }

      // Base64 data URL fallback
      const rawImage = req.body?.image || req.body?.avatar;
      if (typeof rawImage === 'string' && rawImage.startsWith('data:image/')) {
        const matches = rawImage.match(/^data:image\/([a-zA-Z0-9]+);base64,(.+)$/);
        if (matches) {
          const [, format = 'jpeg', base64Data = ''] = matches;
          const ext = format.toLowerCase() === 'png' ? '.png' : (format.toLowerCase() === 'webp' ? '.webp' : '.jpg');
          const buffer = Buffer.from(base64Data, 'base64');
          const uploadDirectory = path.resolve(process.cwd(), 'uploads');
          fs.mkdirSync(uploadDirectory, { recursive: true });
          const filename = `avatar-${crypto.randomBytes(18).toString('hex')}${ext}`;
          const filePath = path.resolve(uploadDirectory, filename);
          fs.writeFileSync(filePath, buffer);
          const user = await authService.updateAvatar(req.user.userId, filename);
          res.status(200).json({ user, message: 'Photo de profil enregistrée.' });
          return;
        }
      }

      throw new BadRequestError('Aucune image fournie');
    } catch (error) {
      next(error);
    }
  }

  async deleteAvatar(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const user = await authService.deleteAvatar(req.user.userId);
      res.status(200).json({ user, message: 'Photo de profil supprimée.' });
    } catch (error) {
      next(error);
    }
  }
}

export const authController = new AuthController();

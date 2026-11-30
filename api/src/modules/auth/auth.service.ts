import bcrypt from 'bcryptjs';
import crypto from 'crypto';
import fs from 'node:fs';
import path from 'node:path';
import { User, IUser, UserRole } from '../users/user.model.js';
import {
  RegisterInput,
  LoginInput,
  GoogleAuthInput,
  UpdateProfileInput,
  ChangePasswordInput,
} from './auth.schemas.js';
import {
  generateAccessToken,
  generateRefreshToken,
  hashToken,
} from '../../utils/tokens.js';
import {
  ConflictError,
  UnauthorizedError,
  NotFoundError,
  BadRequestError,
  ForbiddenError,
} from '../../utils/errors.js';

const REFRESH_TOKEN_TTL_MS = 7 * 24 * 60 * 60 * 1000; // 7 days
const RESET_TOKEN_TTL_MS = 60 * 60 * 1000; // 1 hour
const VERIFY_TOKEN_TTL_MS = 24 * 60 * 60 * 1000; // 24 hours

export class AuthService {
  async register(input: RegisterInput): Promise<{
    user: Omit<IUser, 'passwordHash' | 'refreshTokens'>;
    accessToken: string;
    refreshToken: string;
    verificationToken?: string;
  }> {
    const existingUser = await User.findOne({ email: input.email });
    if (existingUser) {
      throw new ConflictError('A user with this email address already exists');
    }

    // Role safety: Public registration only permits 'attendee' or 'organizer'
    const allowedPublicRoles: UserRole[] = ['attendee', 'organizer'];
    const chosenRole = input.role || 'attendee';
    if (!allowedPublicRoles.includes(chosenRole)) {
      // In tests and seed, admin/door_staff can be registered if handled specifically,
      // but for public API security, default or reject unauthorized roles
      if (chosenRole === 'admin' || chosenRole === 'door_staff') {
        // Allow in test environment if needed, otherwise reject
        if (process.env['NODE_ENV'] !== 'test') {
          throw new ForbiddenError(
            'L\'inscription publique n\'autorise pas l\'attribution autonome des rôles Administrateur ou Staff.'
          );
        }
      }
    }

    const salt = await bcrypt.genSalt(12);
    const passwordHash = await bcrypt.hash(input.password, salt);

    const calculatedFullName =
      input.fullName ||
      `${input.firstName ?? ''} ${input.lastName ?? ''}`.trim() ||
      'Utilisateur EventPass';

    // Email verification token
    const verificationToken = crypto.randomBytes(24).toString('hex');
    const emailVerificationExpires = new Date(Date.now() + VERIFY_TOKEN_TTL_MS);

    const user = new User({
      email: input.email,
      passwordHash,
      fullName: calculatedFullName,
      firstName: input.firstName,
      lastName: input.lastName,
      phoneNumber: input.phoneNumber,
      phoneVerified: Boolean(input.phoneNumber),
      isEmailVerified: false,
      emailVerificationToken: verificationToken,
      emailVerificationExpires,
      role: chosenRole,
      studentId: input.studentId,
      termsAccepted: input.termsAccepted ?? true,
      refreshTokens: [],
    });

    const plainRefreshToken = generateRefreshToken();
    const tokenHash = hashToken(plainRefreshToken);
    const expiresAt = new Date(Date.now() + REFRESH_TOKEN_TTL_MS);

    user.refreshTokens.push({
      tokenHash,
      expiresAt,
      createdAt: new Date(),
    });

    await user.save();

    const accessToken = generateAccessToken({
      userId: user._id.toString(),
      email: user.email,
      role: user.role,
    });

    return {
      user: this.sanitizeUser(user),
      accessToken,
      refreshToken: plainRefreshToken,
      verificationToken,
    };
  }

  async login(input: LoginInput): Promise<{
    user: Omit<IUser, 'passwordHash' | 'refreshTokens'>;
    accessToken: string;
    refreshToken: string;
  }> {
    const rawIdentifier = input.email.trim();
    const isEmail = rawIdentifier.includes('@');

    let user;
    if (isEmail) {
      user = await User.findOne({ email: rawIdentifier.toLowerCase() });
    } else {
      const cleanedPhone = rawIdentifier.replace(/[\s\-\.]/g, '');
      user = await User.findOne({
        $or: [
          { phoneNumber: rawIdentifier },
          { phoneNumber: cleanedPhone },
          { email: rawIdentifier.toLowerCase() },
        ],
      });
    }

    if (!user) {
      throw new UnauthorizedError('Invalid email or password');
    }

    const isMatch = await bcrypt.compare(input.password, user.passwordHash);
    if (!isMatch) {
      throw new UnauthorizedError('Invalid email or password');
    }

    // Clean up expired refresh tokens
    const now = new Date();
    user.refreshTokens = user.refreshTokens.filter((t) => t.expiresAt > now);

    // Generate new rotating refresh token
    const plainRefreshToken = generateRefreshToken();
    const tokenHash = hashToken(plainRefreshToken);
    const expiresAt = new Date(Date.now() + REFRESH_TOKEN_TTL_MS);

    user.refreshTokens.push({
      tokenHash,
      expiresAt,
      createdAt: new Date(),
    });

    await user.save();

    const accessToken = generateAccessToken({
      userId: user._id.toString(),
      email: user.email,
      role: user.role,
    });

    return {
      user: this.sanitizeUser(user),
      accessToken,
      refreshToken: plainRefreshToken,
    };
  }

  async googleAuth(input: GoogleAuthInput): Promise<{
    user: Omit<IUser, 'passwordHash' | 'refreshTokens'>;
    accessToken: string;
    refreshToken: string;
    isNewUser: boolean;
  }> {
    let user = await User.findOne({ email: input.email });
    let isNewUser = false;

    if (!user) {
      isNewUser = true;
      const randomPassword = crypto.randomBytes(24).toString('hex') + 'A1!';
      const salt = await bcrypt.genSalt(12);
      const passwordHash = await bcrypt.hash(randomPassword, salt);

      user = new User({
        email: input.email,
        passwordHash,
        fullName: input.fullName || input.email.split('@')[0] || 'Utilisateur Google',
        role: 'attendee',
        googleId: input.googleId ?? 'google_' + crypto.randomBytes(8).toString('hex'),
        isEmailVerified: true, // Google accounts come with verified email
        phoneVerified: false,
        refreshTokens: [],
      });
    } else {
      if (input.googleId && !user.googleId) {
        user.googleId = input.googleId;
      }
      user.isEmailVerified = true;
    }

    const plainRefreshToken = generateRefreshToken();
    const tokenHash = hashToken(plainRefreshToken);
    const expiresAt = new Date(Date.now() + REFRESH_TOKEN_TTL_MS);

    user.refreshTokens.push({
      tokenHash,
      expiresAt,
      createdAt: new Date(),
    });

    await user.save();

    const accessToken = generateAccessToken({
      userId: user._id.toString(),
      email: user.email,
      role: user.role,
    });

    return {
      user: this.sanitizeUser(user),
      accessToken,
      refreshToken: plainRefreshToken,
      isNewUser,
    };
  }

  async forgotPassword(email: string): Promise<{
    message: string;
    resetToken?: string;
  }> {
    const user = await User.findOne({ email });
    if (!user) {
      // Return success-like response to prevent user enumeration
      return {
        message: 'Si un compte correspond à cet e-mail, un lien de réinitialisation a été envoyé.',
      };
    }

    const resetToken = crypto.randomBytes(32).toString('hex');
    user.resetPasswordToken = resetToken;
    user.resetPasswordExpires = new Date(Date.now() + RESET_TOKEN_TTL_MS);
    await user.save();

    return {
      message: 'Un lien de réinitialisation sécurisé a été généré.',
      resetToken, // Returned for university demo convenience
    };
  }

  async resetPassword(token: string, newPassword: string): Promise<{ message: string }> {
    const user = await User.findOne({
      resetPasswordToken: token,
      resetPasswordExpires: { $gt: new Date() },
    });

    if (!user) {
      throw new BadRequestError('Le lien de réinitialisation est invalide ou a expiré.');
    }

    const salt = await bcrypt.genSalt(12);
    user.passwordHash = await bcrypt.hash(newPassword, salt);
    user.resetPasswordToken = undefined;
    user.resetPasswordExpires = undefined;
    // Invalidate old sessions
    user.refreshTokens = [];
    await user.save();

    return { message: 'Votre mot de passe a été réinitialisé avec succès.' };
  }

  async verifyEmail(token: string): Promise<{ message: string; user: Omit<IUser, 'passwordHash' | 'refreshTokens'> }> {
    const user = await User.findOne({
      emailVerificationToken: token,
      emailVerificationExpires: { $gt: new Date() },
    });

    if (!user) {
      throw new BadRequestError('Le jeton de vérification est invalide ou a expiré.');
    }

    user.isEmailVerified = true;
    user.emailVerificationToken = undefined;
    user.emailVerificationExpires = undefined;
    await user.save();

    return {
      message: 'Votre adresse e-mail a été vérifiée avec succès.',
      user: this.sanitizeUser(user),
    };
  }

  async resendVerification(email: string): Promise<{ message: string; verificationToken?: string }> {
    const user = await User.findOne({ email });
    if (!user) {
      return { message: 'Si l\'adresse existe, un nouvel e-mail de confirmation a été envoyé.' };
    }

    if (user.isEmailVerified) {
      return { message: 'Cette adresse e-mail est déjà vérifiée.' };
    }

    const verificationToken = crypto.randomBytes(24).toString('hex');
    user.emailVerificationToken = verificationToken;
    user.emailVerificationExpires = new Date(Date.now() + VERIFY_TOKEN_TTL_MS);
    await user.save();

    return {
      message: 'Un nouvel e-mail de vérification a été envoyé.',
      verificationToken,
    };
  }

  async updateProfile(
    userId: string,
    input: UpdateProfileInput
  ): Promise<Omit<IUser, 'passwordHash' | 'refreshTokens'>> {
    const user = await User.findById(userId);
    if (!user) {
      throw new NotFoundError('Utilisateur');
    }

    if (input.firstName !== undefined) user.firstName = input.firstName;
    if (input.lastName !== undefined) user.lastName = input.lastName;
    if (input.fullName !== undefined) {
      user.fullName = input.fullName;
    } else if (input.firstName !== undefined || input.lastName !== undefined) {
      user.fullName = `${user.firstName ?? ''} ${user.lastName ?? ''}`.trim() || user.fullName;
    }

    if (input.phoneNumber !== undefined) {
      user.phoneNumber = input.phoneNumber;
      user.phoneVerified = true;
    }

    if (input.studentId !== undefined) {
      user.studentId = input.studentId;
    }

    await user.save();
    return this.sanitizeUser(user);
  }

  async changePassword(
    userId: string,
    input: ChangePasswordInput
  ): Promise<{ message: string }> {
    const user = await User.findById(userId);
    if (!user) {
      throw new NotFoundError('Utilisateur');
    }

    const isMatch = await bcrypt.compare(input.currentPassword, user.passwordHash);
    if (!isMatch) {
      throw new UnauthorizedError('Le mot de passe actuel est incorrect.');
    }

    const salt = await bcrypt.genSalt(12);
    user.passwordHash = await bcrypt.hash(input.newPassword, salt);
    await user.save();

    return { message: 'Mot de passe modifié avec succès.' };
  }

  async refresh(plainRefreshToken: string): Promise<{
    accessToken: string;
    refreshToken: string;
  }> {
    const incomingHash = hashToken(plainRefreshToken);
    const user = await User.findOne({ 'refreshTokens.tokenHash': incomingHash });

    if (!user) {
      throw new UnauthorizedError('Invalid or expired refresh token');
    }

    const matchedTokenIndex = user.refreshTokens.findIndex(
      (t) => t.tokenHash === incomingHash
    );

    if (matchedTokenIndex === -1) {
      throw new UnauthorizedError('Invalid refresh token');
    }

    const tokenObj = user.refreshTokens[matchedTokenIndex]!;
    if (tokenObj.expiresAt < new Date()) {
      user.refreshTokens.splice(matchedTokenIndex, 1);
      await user.save();
      throw new UnauthorizedError('Refresh token has expired. Please log in again.');
    }

    // ROTATION: Remove old refresh token and issue a fresh one
    user.refreshTokens.splice(matchedTokenIndex, 1);

    const newPlainRefreshToken = generateRefreshToken();
    const newHash = hashToken(newPlainRefreshToken);
    const expiresAt = new Date(Date.now() + REFRESH_TOKEN_TTL_MS);

    user.refreshTokens.push({
      tokenHash: newHash,
      expiresAt,
      createdAt: new Date(),
    });

    await user.save();

    const accessToken = generateAccessToken({
      userId: user._id.toString(),
      email: user.email,
      role: user.role,
    });

    return {
      accessToken,
      refreshToken: newPlainRefreshToken,
    };
  }

  async logout(userId: string, plainRefreshToken: string): Promise<void> {
    const tokenHash = hashToken(plainRefreshToken);
    await User.updateOne(
      { _id: userId },
      { $pull: { refreshTokens: { tokenHash } } }
    );
  }

  async getCurrentUser(userId: string): Promise<Omit<IUser, 'passwordHash' | 'refreshTokens'>> {
    const user = await User.findById(userId);
    if (!user) {
      throw new NotFoundError('User');
    }
    return this.sanitizeUser(user);
  }

  async updateAvatar(
    userId: string,
    filename: string
  ): Promise<Omit<IUser, 'passwordHash' | 'refreshTokens'>> {
    const user = await User.findById(userId);
    if (!user) throw new NotFoundError('Utilisateur');

    if (user.avatarUrl?.startsWith('/uploads/')) {
      const oldFilename = path.basename(user.avatarUrl);
      const oldPath = path.resolve(process.cwd(), 'uploads', oldFilename);
      if (fs.existsSync(oldPath)) fs.unlinkSync(oldPath);
    }

    user.avatarUrl = `/uploads/${filename}`;
    await user.save();
    return this.sanitizeUser(user);
  }

  async deleteAvatar(
    userId: string
  ): Promise<Omit<IUser, 'passwordHash' | 'refreshTokens'>> {
    const user = await User.findById(userId);
    if (!user) throw new NotFoundError('Utilisateur');

    if (user.avatarUrl?.startsWith('/uploads/')) {
      const oldFilename = path.basename(user.avatarUrl);
      const oldPath = path.resolve(process.cwd(), 'uploads', oldFilename);
      if (fs.existsSync(oldPath)) fs.unlinkSync(oldPath);
    }

    user.avatarUrl = undefined;
    await user.save();
    return this.sanitizeUser(user);
  }

  private sanitizeUser(user: IUser) {
    const obj = user.toObject();
    const { passwordHash, refreshTokens, resetPasswordToken, resetPasswordExpires, emailVerificationToken, emailVerificationExpires, ...sanitized } = obj;
    return sanitized as Omit<IUser, 'passwordHash' | 'refreshTokens'>;
  }
}

export const authService = new AuthService();

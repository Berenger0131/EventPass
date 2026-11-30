import { z } from 'zod';

export const registerSchema = z.object({
  email: z.string().email('Format d\'adresse e-mail invalide').toLowerCase().trim(),
  password: z
    .string()
    .min(8, 'Le mot de passe doit comporter au moins 8 caractères')
    .regex(/[A-Z]/, 'Le mot de passe doit contenir au moins une lettre majuscule')
    .regex(/[a-z]/, 'Le mot de passe doit contenir au moins une lettre minuscule')
    .regex(/[0-9]/, 'Le mot de passe doit contenir au moins un chiffre'),
  fullName: z.string().min(2, 'Le nom doit comporter au moins 2 caractères').trim().optional(),
  firstName: z.string().trim().optional(),
  lastName: z.string().trim().optional(),
  phoneNumber: z.string().trim().optional(),
  role: z.enum(['attendee', 'organizer', 'door_staff', 'admin']).default('attendee'),
  studentId: z.string().optional(),
  termsAccepted: z.boolean().optional(),
});

export const loginSchema = z.object({
  email: z.string().min(1, 'L\'adresse e-mail ou le numéro de téléphone est requis').trim(),
  password: z.string().min(1, 'Le mot de passe est requis'),
});

export const googleAuthSchema = z.object({
  email: z.string().email('Format d\'adresse e-mail invalide').toLowerCase().trim(),
  fullName: z.string().optional(),
  googleId: z.string().optional(),
  idToken: z.string().optional(),
});

export const forgotPasswordSchema = z.object({
  email: z.string().email('Format d\'adresse e-mail invalide').toLowerCase().trim(),
});

export const resetPasswordSchema = z.object({
  token: z.string().min(1, 'Le jeton de réinitialisation est requis'),
  newPassword: z
    .string()
    .min(8, 'Le mot de passe doit comporter au moins 8 caractères')
    .regex(/[A-Z]/, 'Le mot de passe doit contenir au moins une lettre majuscule')
    .regex(/[a-z]/, 'Le mot de passe doit contenir au moins une lettre minuscule')
    .regex(/[0-9]/, 'Le mot de passe doit contenir au moins un chiffre'),
});

export const verifyEmailSchema = z.object({
  token: z.string().min(1, 'Le jeton de vérification est requis'),
});

export const resendVerificationSchema = z.object({
  email: z.string().email('Format d\'adresse e-mail invalide').toLowerCase().trim(),
});

export const updateProfileSchema = z.object({
  fullName: z.string().min(2).trim().optional(),
  firstName: z.string().trim().optional(),
  lastName: z.string().trim().optional(),
  phoneNumber: z.string().trim().optional(),
  studentId: z.string().optional(),
});

export const changePasswordSchema = z.object({
  currentPassword: z.string().min(1, 'Le mot de passe actuel est requis'),
  newPassword: z
    .string()
    .min(8, 'Le nouveau mot de passe doit comporter au moins 8 caractères')
    .regex(/[A-Z]/, 'Le mot de passe doit contenir au moins une lettre majuscule')
    .regex(/[a-z]/, 'Le mot de passe doit contenir au moins une lettre minuscule')
    .regex(/[0-9]/, 'Le mot de passe doit contenir au moins un chiffre'),
});

export const refreshSchema = z.object({
  refreshToken: z.string().min(1, 'Refresh token is required'),
});

export const logoutSchema = z.object({
  refreshToken: z.string().min(1, 'Refresh token is required'),
});

export type RegisterInput = z.infer<typeof registerSchema>;
export type LoginInput = z.infer<typeof loginSchema>;
export type GoogleAuthInput = z.infer<typeof googleAuthSchema>;
export type ForgotPasswordInput = z.infer<typeof forgotPasswordSchema>;
export type ResetPasswordInput = z.infer<typeof resetPasswordSchema>;
export type VerifyEmailInput = z.infer<typeof verifyEmailSchema>;
export type ResendVerificationInput = z.infer<typeof resendVerificationSchema>;
export type UpdateProfileInput = z.infer<typeof updateProfileSchema>;
export type ChangePasswordInput = z.infer<typeof changePasswordSchema>;
export type RefreshInput = z.infer<typeof refreshSchema>;
export type LogoutInput = z.infer<typeof logoutSchema>;

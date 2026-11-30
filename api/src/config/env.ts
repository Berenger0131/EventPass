// Startup-only environment schema: all deployment configuration is validated before routes start.
import dotenv from 'dotenv';
import { z } from 'zod';

dotenv.config();

const positiveInteger = z.string().transform((value, context) => {
  const parsed = Number(value);
  if (!Number.isInteger(parsed) || parsed <= 0) {
    context.addIssue({ code: z.ZodIssueCode.custom, message: 'Must be a positive integer' });
    return z.NEVER;
  }
  return parsed;
});

const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: positiveInteger.default('5000'),
  MONGODB_URI: z.string().trim().min(1, 'MONGODB_URI is required'),
  JWT_ACCESS_SECRET: z.string().min(32, 'JWT_ACCESS_SECRET must be at least 32 chars'),
  JWT_REFRESH_SECRET: z.string().min(32, 'JWT_REFRESH_SECRET must be at least 32 chars'),
  JWT_ACCESS_EXPIRES_IN: z.string().trim().min(1).default('15m'),
  JWT_REFRESH_EXPIRES_IN: z.string().trim().min(1).default('7d'),
  TICKET_SIGN_SECRET: z.string().min(32, 'TICKET_SIGN_SECRET must be at least 32 chars'),
  RATE_LIMIT_WINDOW_MS: positiveInteger.default('900000'),
  RATE_LIMIT_MAX: positiveInteger.default('100'),
  BODY_LIMIT: z.string().trim().regex(/^\d+(b|kb|mb)$/i, 'BODY_LIMIT must look like 1mb').default('10mb'),
  // Development defaults to all origins so Flutter Web on a random localhost port can connect.
  CORS_ORIGINS: z.string().trim().default('*'),
});

const parsed = envSchema.safeParse(process.env);

if (!parsed.success) {
  console.error('Invalid environment variables:', parsed.error.format());
  throw new Error('Environment configuration validation failed');
}

const corsOrigins = parsed.data.CORS_ORIGINS
  .split(',')
  .map((origin) => origin.trim())
  .filter(Boolean);

export const env = {
  ...parsed.data,
  CORS_ORIGINS: corsOrigins.length === 1 && corsOrigins[0] === '*'
    ? true
    : corsOrigins,
};

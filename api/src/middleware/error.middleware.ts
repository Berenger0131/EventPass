// Central error boundary: every API failure is returned as a stable { error } payload.
import { Request, Response, NextFunction } from 'express';
import { AppError } from '../utils/errors.js';
import { env } from '../config/env.js';

export function errorHandler(
  err: Error,
  _req: Request,
  res: Response,
  _next: NextFunction
): void {
  if (err instanceof AppError) {
    res.status(err.statusCode).json({
      error: {
        code: err.code,
        message: err.message,
        ...(err.details ? { details: err.details } : {}),
      },
    });
    return;
  }

  if (err instanceof SyntaxError) {
    res.status(400).json({
      error: { code: 'INVALID_JSON', message: 'Request body contains invalid JSON.' },
    });
    return;
  }

  const rawError = err as Error & { status?: number; type?: string };
  if (rawError.status === 413 || rawError.type === 'entity.too.large') {
    res.status(413).json({
      error: { code: 'PAYLOAD_TOO_LARGE', message: 'Request payload exceeds the allowed size.' },
    });
    return;
  }

  // Handle Mongoose duplicate key errors (11000)
  if ((err as unknown as { code?: number }).code === 11000) {
    const key = Object.keys((err as unknown as { keyValue?: Record<string, unknown> }).keyValue || {})[0] || 'field';
    res.status(409).json({
      error: {
        code: 'DUPLICATE_KEY',
        message: `Resource with duplicate value for '${key}' already exists.`,
      },
    });
    return;
  }

  // Handle Mongoose CastError (e.g. invalid ObjectId)
  if (err.name === 'CastError') {
    res.status(400).json({
      error: { code: 'INVALID_ID', message: 'Invalid resource identifier format.' },
    });
    return;
  }

  const multerError = err as Error & { code?: string; field?: string };
  if (multerError.code === 'LIMIT_FILE_SIZE') {
    res.status(413).json({
      error: { code: 'PAYLOAD_TOO_LARGE', message: 'La photo dépasse la taille maximale de 5 Mo.' },
    });
    return;
  }
  if (multerError.code === 'LIMIT_UNEXPECTED_FILE') {
    res.status(422).json({
      error: { code: 'VALIDATION_ERROR', message: 'Format de fichier invalide. Utilisez JPEG, PNG ou WebP.' },
    });
    return;
  }

  if (env.NODE_ENV !== 'production') {
    console.error('Unhandled Server Error:', err.message, err.stack?.split('\n')[1]);
  }

  res.status(500).json({
    error: {
      code: 'INTERNAL_SERVER_ERROR',
      message: env.NODE_ENV === 'production' ? 'An unexpected internal error occurred' : err.message,
    },
  });
}

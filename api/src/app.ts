// HTTP composition root: applies security middleware and mounts versioned API modules.
import express from 'express';
import helmet from 'helmet';
import cors from 'cors';
import path from 'node:path';
import { env } from './config/env.js';
import { globalRateLimiter } from './middleware/rateLimiter.middleware.js';
import { errorHandler } from './middleware/error.middleware.js';
import authRoutes from './modules/auth/auth.routes.js';
import clubRoutes from './modules/clubs/club.routes.js';
import eventRoutes from './modules/events/event.routes.js';
import ticketRoutes from './modules/tickets/ticket.routes.js';
import checkinRoutes from './modules/checkin/checkin.routes.js';
import dashboardRoutes from './modules/dashboard/dashboard.routes.js';

export function createApp() {
  const app = express();

  app.disable('x-powered-by');
  app.use(
    helmet({
      crossOriginResourcePolicy: { policy: 'cross-origin' },
      crossOriginOpenerPolicy: false,
    })
  );
  app.use(
    cors({
      origin: env.CORS_ORIGINS,
      credentials: true,
    })
  );
  app.use(express.json({ limit: env.BODY_LIMIT }));
  app.use(express.urlencoded({ extended: false, limit: env.BODY_LIMIT }));
  app.use(globalRateLimiter);

  app.use('/uploads', express.static(path.resolve(process.cwd(), 'uploads')));

  app.get('/health', (_req, res) => {
    res.status(200).json({ status: 'ok', timestamp: new Date().toISOString() });
  });

  app.use('/api/v1/auth', authRoutes);
  app.use('/api/v1/clubs', clubRoutes);
  app.use('/api/v1/events', eventRoutes);
  app.use('/api/v1/tickets', ticketRoutes);
  app.use('/api/v1/checkin', checkinRoutes);
  app.use('/api/v1/dashboard', dashboardRoutes);

  app.use((_req, res) => {
    res.status(404).json({
      error: {
        code: 'ROUTE_NOT_FOUND',
        message: 'The requested API route was not found.',
      },
    });
  });
  app.use(errorHandler);
  return app;
}

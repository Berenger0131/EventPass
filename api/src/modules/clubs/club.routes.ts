import { Router } from 'express';
import { clubController } from './club.controller.js';
import { validate } from '../../middleware/validate.middleware.js';
import { requireAuth } from '../../middleware/auth.middleware.js';
import { requireRole } from '../../middleware/role.middleware.js';
import {
  createClubSchema,
  updateClubSchema,
  clubQuerySchema,
  clubParamsSchema,
} from './club.schemas.js';

const router = Router();

router.get(
  '/',
  validate({ query: clubQuerySchema }),
  clubController.getAll
);

router.get(
  '/:id',
  validate({ params: clubParamsSchema }),
  clubController.getById
);

router.post(
  '/',
  requireAuth,
  requireRole('organizer', 'admin'),
  validate({ body: createClubSchema }),
  clubController.create
);

router.put(
  '/:id',
  requireAuth,
  requireRole('organizer', 'admin'),
  validate({ params: clubParamsSchema, body: updateClubSchema }),
  clubController.update
);

router.patch(
  '/:id',
  requireAuth,
  requireRole('organizer', 'admin'),
  validate({ params: clubParamsSchema, body: updateClubSchema }),
  clubController.update
);

router.delete(
  '/:id',
  requireAuth,
  requireRole('organizer', 'admin'),
  validate({ params: clubParamsSchema }),
  clubController.delete
);

export default router;

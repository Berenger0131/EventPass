import { Router } from 'express';
import { checkInController } from './checkin.controller.js';
import { requireAuth } from '../../middleware/auth.middleware.js';
import { requireRole } from '../../middleware/role.middleware.js';
import { validate } from '../../middleware/validate.middleware.js';
import { verifyCheckInSchema, syncCheckInSchema } from './checkin.schemas.js';

const router = Router();

router.post(
  '/verify',
  requireAuth,
  requireRole('door_staff', 'organizer', 'admin'),
  validate({ body: verifyCheckInSchema }),
  checkInController.verify,
);

router.post(
  '/sync',
  requireAuth,
  requireRole('door_staff', 'organizer', 'admin'),
  validate({ body: syncCheckInSchema }),
  checkInController.sync,
);

export default router;

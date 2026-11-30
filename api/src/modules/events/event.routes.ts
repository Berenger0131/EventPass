import { Router } from 'express';
import { eventController } from './event.controller.js';
import { validate } from '../../middleware/validate.middleware.js';
import { requireAuth } from '../../middleware/auth.middleware.js';
import { requireRole } from '../../middleware/role.middleware.js';
import {
  createEventSchema,
  updateEventSchema,
  eventQuerySchema,
  eventParamsSchema,
} from './event.schemas.js';
import { ticketController } from '../tickets/ticket.controller.js';
import { bookTicketSchema } from '../tickets/ticket.schemas.js';

const router = Router();

router.get(
  '/',
  validate({ query: eventQuerySchema }),
  eventController.getAll
);

router.get(
  '/:id',
  validate({ params: eventParamsSchema }),
  eventController.getById
);

router.post(
  '/',
  requireAuth,
  requireRole('organizer', 'admin'),
  validate({ body: createEventSchema }),
  eventController.create
);

router.put(
  '/:id',
  requireAuth,
  requireRole('organizer', 'admin'),
  validate({ params: eventParamsSchema, body: updateEventSchema }),
  eventController.update
);

router.delete(
  '/:id',
  requireAuth,
  requireRole('organizer', 'admin'),
  validate({ params: eventParamsSchema }),
  eventController.delete
);

router.post('/:id/register', requireAuth, requireRole('attendee'), validate({ params: eventParamsSchema, body: bookTicketSchema }), ticketController.bookTicket);
router.post('/:id/waitlist', requireAuth, requireRole('attendee'), ticketController.joinWaitlist);

export default router;

import { Router } from 'express';
import { ticketController } from './ticket.controller.js';
import { requireAuth } from '../../middleware/auth.middleware.js';
import { requireRole } from '../../middleware/role.middleware.js';

const router = Router();

router.get('/my', requireAuth, requireRole('attendee'), ticketController.getMyTickets);
router.get('/:id', requireAuth, requireRole('attendee', 'door_staff', 'organizer'), ticketController.getTicketById);
router.delete('/:id', requireAuth, requireRole('attendee'), ticketController.cancelTicket);

export default router;

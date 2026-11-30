import { Router } from 'express';
import { dashboardController } from './dashboard.controller.js';
import { requireAuth } from '../../middleware/auth.middleware.js';
import { requireRole } from '../../middleware/role.middleware.js';

const router = Router();

router.get('/events/:id/stats', requireAuth, requireRole('organizer', 'admin'), dashboardController.getEventStats);
router.get('/events/:id', requireAuth, requireRole('organizer', 'admin'), dashboardController.getEventStats);

export default router;

import { Request, Response, NextFunction } from 'express';
import { dashboardService } from './dashboard.service.js';
import { UnauthorizedError } from '../../utils/errors.js';

export class DashboardController {
  async getEventStats(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const result = await dashboardService.getEventStats(
        req.params['id'] as string,
        req.user.userId,
        req.user.role,
      );
      res.status(200).json(result);
    } catch (err) { next(err); }
  }
}

export const dashboardController = new DashboardController();

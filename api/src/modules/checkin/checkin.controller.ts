import { Request, Response, NextFunction } from 'express';
import { checkInService } from './checkin.service.js';
import { UnauthorizedError } from '../../utils/errors.js';

export class CheckInController {
  async verify(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const result = await checkInService.verifyCheckIn({
        qrPayload: req.body.qrPayload,
        deviceTimestamp: req.body.deviceTimestamp,
        verifiedById: req.user.userId,
        verifierRole: req.user.role,
      });
      res.status(200).json(result);
    } catch (err) { next(err); }
  }

  async sync(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const result = await checkInService.syncOfflineCheckIns(
        req.body.items,
        req.user.userId,
        req.user.role,
      );
      res.status(200).json(result);
    } catch (err) { next(err); }
  }
}

export const checkInController = new CheckInController();

import { Request, Response, NextFunction } from 'express';
import { UserRole } from '../modules/users/user.model.js';
import { ForbiddenError, UnauthorizedError } from '../utils/errors.js';

export function requireRole(...allowedRoles: UserRole[]) {
  return (req: Request, _res: Response, next: NextFunction): void => {
    if (!req.user) {
      throw new UnauthorizedError();
    }

    if (!allowedRoles.includes(req.user.role)) {
      throw new ForbiddenError(
        `Action restricted to roles: [${allowedRoles.join(', ')}]. Current role: '${req.user.role}'`
      );
    }

    next();
  };
}

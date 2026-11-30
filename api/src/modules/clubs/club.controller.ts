import { Request, Response, NextFunction } from 'express';
import { clubService } from './club.service.js';
import { CreateClubInput, UpdateClubInput, ClubQueryInput } from './club.schemas.js';
import { UnauthorizedError } from '../../utils/errors.js';

export class ClubController {
  async create(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const club = await clubService.createClub(req.body as CreateClubInput, req.user.userId);
      res.status(201).json({ club });
    } catch (error) {
      next(error);
    }
  }

  async getAll(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const result = await clubService.getClubs(req.query as unknown as ClubQueryInput);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  async getById(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const club = await clubService.getClubById(req.params.id as string);
      res.status(200).json({ club });
    } catch (error) {
      next(error);
    }
  }

  async update(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const club = await clubService.updateClub(
        req.params.id as string,
        req.body as UpdateClubInput,
        req.user.userId,
        req.user.role
      );
      res.status(200).json({ club });
    } catch (error) {
      next(error);
    }
  }

  async delete(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      await clubService.deleteClub(req.params.id as string, req.user.userId, req.user.role);
      res.status(200).json({ message: 'Club successfully deleted' });
    } catch (error) {
      next(error);
    }
  }
}

export const clubController = new ClubController();

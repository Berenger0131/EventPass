import { Request, Response, NextFunction } from 'express';
import { eventService } from './event.service.js';
import { CreateEventInput, UpdateEventInput, EventQueryInput } from './event.schemas.js';
import { UnauthorizedError } from '../../utils/errors.js';

export class EventController {
  async create(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const event = await eventService.createEvent(
        req.body as CreateEventInput,
        req.user.userId,
        req.user.role
      );
      res.status(201).json({ event });
    } catch (error) {
      next(error);
    }
  }

  async getAll(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const result = await eventService.getEvents(req.query as unknown as EventQueryInput);
      res.status(200).json(result);
    } catch (error) {
      next(error);
    }
  }

  async getById(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      const event = await eventService.getEventById(req.params.id as string);
      res.status(200).json({ event });
    } catch (error) {
      next(error);
    }
  }

  async update(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const event = await eventService.updateEvent(
        req.params.id as string,
        req.body as UpdateEventInput,
        req.user.userId,
        req.user.role
      );
      res.status(200).json({ event });
    } catch (error) {
      next(error);
    }
  }

  async delete(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      await eventService.deleteEvent(req.params.id as string, req.user.userId, req.user.role);
      res.status(200).json({ message: 'Event successfully deleted' });
    } catch (error) {
      next(error);
    }
  }
}

export const eventController = new EventController();

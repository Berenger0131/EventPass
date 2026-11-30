import { Request, Response, NextFunction } from 'express';
import { ticketService } from './ticket.service.js';
import { UnauthorizedError } from '../../utils/errors.js';

export class TicketController {
  async bookTicket(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const ticket = await ticketService.bookTicket(
        req.params['id'] as string,
        req.user.userId,
        req.body as { paymentMethod?: string; paymentReference?: string },
      );
      res.status(201).json({ ticket });
    } catch (err) { next(err); }
  }

  async joinWaitlist(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      await ticketService.joinWaitlist(req.params['id'] as string, req.user.userId);
      res.status(200).json({ message: 'Successfully joined the waiting list' });
    } catch (err) { next(err); }
  }

  async getMyTickets(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const tickets = await ticketService.getMyTickets(req.user.userId, req.query['status'] as string | undefined);
      res.status(200).json({ tickets });
    } catch (err) { next(err); }
  }

  async getTicketById(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      const ticket = await ticketService.getTicketById(req.params['id'] as string, req.user.userId, req.user.role);
      res.status(200).json({ ticket });
    } catch (err) { next(err); }
  }

  async cancelTicket(req: Request, res: Response, next: NextFunction): Promise<void> {
    try {
      if (!req.user) throw new UnauthorizedError();
      await ticketService.cancelTicket(req.params['id'] as string, req.user.userId);
      res.status(200).json({ message: 'Ticket cancelled successfully' });
    } catch (err) { next(err); }
  }
}

export const ticketController = new TicketController();

import { Types } from 'mongoose';
import { Ticket, ITicket } from './ticket.model.js';
import { Event } from '../events/event.model.js';
import { generateSignedQRPayload, signTicketData } from '../../utils/crypto.js';
import { NotFoundError, ForbiddenError, AppError, ConflictError } from '../../utils/errors.js';

function generateTicketNumber(): string {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  let code = 'EP-';
  for (let i = 0; i < 8; i++) {
    code += chars[Math.floor(Math.random() * chars.length)];
  }
  return code;
}

export class TicketService {
  async bookTicket(
    eventId: string,
    userId: string,
    payment?: { paymentMethod?: string; paymentReference?: string },
  ): Promise<ITicket> {
    // Prevent duplicate booking
    const existingTicket = await Ticket.findOne({
      eventId: new Types.ObjectId(eventId),
      userId: new Types.ObjectId(userId),
      status: { $ne: 'cancelled' },
    });
    if (existingTicket) {
      throw new ConflictError('You already have an active ticket for this event');
    }

    // Atomically increment registeredCount if under capacity
    const updatedEvent = await Event.findOneAndUpdate(
      {
        _id: new Types.ObjectId(eventId),
        status: 'published',
        $expr: { $lt: ['$registeredCount', '$capacity'] },
      },
      { $inc: { registeredCount: 1 } },
      { new: true }
    );

    if (!updatedEvent) {
      const event = await Event.findById(eventId);
      if (!event) throw new NotFoundError('Event');
      if (event.status !== 'published') throw new AppError('EVENT_NOT_AVAILABLE', 'This event is not accepting registrations', 400);
      throw new AppError('EVENT_FULL', 'This event is sold out. You can join the waiting list.', 409);
    }

    const ticketNumber = generateTicketNumber();
    const timestamp = Date.now();
    const ticketId = new Types.ObjectId().toString();

    const qrPayload = generateSignedQRPayload({
      ticketId,
      ticketNumber,
      eventId,
      userId,
      timestamp,
    });

    const signature = signTicketData({ ticketId, ticketNumber, eventId, userId, timestamp });

    const ticket = new Ticket({
      _id: new Types.ObjectId(ticketId),
      eventId: new Types.ObjectId(eventId),
      userId: new Types.ObjectId(userId),
      ticketNumber,
      status: 'issued',
      qrPayload,
      signature,
      paymentMethod: payment?.paymentMethod,
      paymentReference: payment?.paymentReference
        ? `****${payment.paymentReference.replace(/\D/g, '').slice(-4)}`
        : undefined,
    });

    return ticket.save();
  }

  async getMyTickets(userId: string, status?: string): Promise<ITicket[]> {
    const filter: Record<string, unknown> = { userId: new Types.ObjectId(userId) };
    if (status) filter.status = status;
    return Ticket.find(filter)
      .populate('eventId', 'title startDate venue status')
      .sort({ createdAt: -1 });
  }

  async getTicketById(ticketId: string, requesterId: string, requesterRole: string): Promise<ITicket> {
    const ticket = await Ticket.findById(ticketId)
      .populate('eventId', 'title startDate venue doorStaffIds');
    if (!ticket) throw new NotFoundError('Ticket');

    if (requesterRole === 'attendee' && ticket.userId.toString() !== requesterId) {
      throw new ForbiddenError('You can only view your own tickets');
    }

    return ticket;
  }

  async cancelTicket(ticketId: string, userId: string): Promise<void> {
    const ticket = await Ticket.findById(ticketId);
    if (!ticket) throw new NotFoundError('Ticket');
    if (ticket.userId.toString() !== userId) throw new ForbiddenError('You can only cancel your own tickets');
    if (ticket.status === 'cancelled') throw new AppError('ALREADY_CANCELLED', 'Ticket is already cancelled', 400);
    if (ticket.status === 'used') throw new AppError('TICKET_USED', 'Cannot cancel a ticket that has already been used', 400);

    ticket.status = 'cancelled';
    await ticket.save();

    // Atomic decrement + promote waiting list
    const event = await Event.findByIdAndUpdate(
      ticket.eventId,
      { $inc: { registeredCount: -1 } },
      { new: true }
    );

    if (event && event.waitingList.length > 0) {
      const next = event.waitingList[0]!;
      event.waitingList.shift();
      await event.save();

      // Auto-promote: book a ticket for the waiting list user
      try {
        await this.bookTicket(ticket.eventId.toString(), next.userId.toString());
        // In production: send notification to next.userId
      } catch {
        // If promotion fails, we still cancelled the ticket
      }
    }
  }

  async joinWaitlist(eventId: string, userId: string): Promise<void> {
    const event = await Event.findById(eventId);
    if (!event) throw new NotFoundError('Event');
    if (event.status !== 'published') throw new AppError('EVENT_NOT_AVAILABLE', 'Event is not accepting registrations', 400);

    // Check if already registered
    const existingTicket = await Ticket.findOne({
      eventId: new Types.ObjectId(eventId),
      userId: new Types.ObjectId(userId),
      status: { $ne: 'cancelled' },
    });
    if (existingTicket) throw new ConflictError('You already have an active ticket for this event');

    // Check if already on waitlist
    const alreadyOnWaitlist = event.waitingList.some((w) => w.userId.toString() === userId);
    if (alreadyOnWaitlist) throw new ConflictError('You are already on the waiting list');

    event.waitingList.push({ userId: new Types.ObjectId(userId), joinedAt: new Date() });
    await event.save();
  }
}

export const ticketService = new TicketService();

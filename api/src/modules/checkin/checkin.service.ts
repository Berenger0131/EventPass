import { Types } from 'mongoose';
import { CheckIn } from './checkin.model.js';
import { Ticket } from '../tickets/ticket.model.js';
import { Event } from '../events/event.model.js';
import { verifySignedQRPayload } from '../../utils/crypto.js';
import { AppError, ForbiddenError, NotFoundError } from '../../utils/errors.js';

export interface VerifyCheckInInput {
  qrPayload: string;
  deviceTimestamp: string;
  verifiedById: string;
  verifierRole: string;
}

export interface SyncItem {
  qrPayload: string;
  deviceTimestamp: string;
}

export class CheckInService {
  async verifyCheckIn(input: VerifyCheckInInput) {
    let ticketId: string;
    let eventId: string;
    let userId: string;

    const payloadResult = verifySignedQRPayload(input.qrPayload);
    if (payloadResult.isValid) {
      ticketId = payloadResult.ticketId;
      eventId = payloadResult.eventId;
      userId = payloadResult.userId;
    } else {
      // Fallback: Check if the input is a direct ticket number (e.g. EP-...)
      const cleanedCode = input.qrPayload.trim().toUpperCase();
      const ticketByNumber = await Ticket.findOne({ ticketNumber: cleanedCode });
      if (ticketByNumber) {
        ticketId = ticketByNumber._id.toString();
        eventId = ticketByNumber.eventId.toString();
        userId = ticketByNumber.userId.toString();
      } else {
        throw new AppError('INVALID_QR', 'QR code ou code de billet invalide ou falsifié', 400);
      }
    }

    const ticket = await Ticket.findById(ticketId);
    if (!ticket) throw new NotFoundError('Ticket');
    if (ticket.status === 'cancelled') throw new AppError('TICKET_CANCELLED', 'This ticket has been cancelled', 400);
    if (ticket.status === 'used') throw new AppError('ALREADY_CHECKED_IN', 'This ticket has already been used for entry', 409);

    const event = await Event.findById(eventId);
    if (!event) throw new NotFoundError('Event');

    // Authorization: door staff must be assigned to this event (or organizer/admin)
    if (input.verifierRole === 'door_staff') {
      const isAssigned = event.doorStaffIds.some((id) => id.toString() === input.verifiedById);
      if (!isAssigned) throw new ForbiddenError('You are not authorized to check in attendees for this event');
    }

    // Atomic check-in: create unique checkIn record
    const existing = await CheckIn.findOne({ ticketId: new Types.ObjectId(ticketId) });
    if (existing) throw new AppError('ALREADY_CHECKED_IN', 'This ticket has already been used for entry', 409);

    const checkIn = new CheckIn({
      ticketId: new Types.ObjectId(ticketId),
      eventId: new Types.ObjectId(eventId),
      attendeeId: new Types.ObjectId(userId),
      verifiedById: new Types.ObjectId(input.verifiedById),
      deviceTimestamp: new Date(input.deviceTimestamp),
      syncedAt: new Date(),
      isOfflineSync: false,
    });

    await checkIn.save();

    // Mark ticket as used
    ticket.status = 'used';
    await ticket.save();

    // Increment checkedInCount
    await Event.findByIdAndUpdate(eventId, { $inc: { checkedInCount: 1 } });

    return { checkIn, message: 'Entry validated successfully' };
  }

  async syncOfflineCheckIns(items: SyncItem[], verifiedById: string, verifierRole: string) {
    const results = [];

    for (const item of items) {
      try {
        const result = await this.verifyCheckIn({
          qrPayload: item.qrPayload,
          deviceTimestamp: item.deviceTimestamp,
          verifiedById,
          verifierRole,
        });
        results.push({ status: 'success', qrPayload: item.qrPayload, checkInId: result.checkIn._id });
      } catch (err: unknown) {
        const e = err as { message?: string; code?: string };
        results.push({ status: 'error', qrPayload: item.qrPayload, error: e.message, code: e.code });
      }
    }

    return { synced: results.filter((r) => r.status === 'success').length, total: results.length, results };
  }
}

export const checkInService = new CheckInService();

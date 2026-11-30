import { Event } from '../events/event.model.js';
import { Ticket } from '../tickets/ticket.model.js';
import { CheckIn } from '../checkin/checkin.model.js';
import { Club } from '../clubs/club.model.js';
import { NotFoundError, ForbiddenError } from '../../utils/errors.js';

export class DashboardService {
  async getEventStats(eventId: string, requesterId: string, requesterRole: string) {
    const event = await Event.findById(eventId);
    if (!event) throw new NotFoundError('Event');

    const club = await Club.findById(event.clubId);
    if (!club) throw new NotFoundError('Club');

    const canManage = requesterRole === 'admin' ||
      club.ownerId.toString() === requesterId ||
      event.createdBy?.toString() === requesterId;
    if (!canManage) {
      throw new ForbiddenError('Access restricted to event organizer or admin');
    }

    const [totalTickets, cancelledTickets, checkIns] = await Promise.all([
      Ticket.countDocuments({ eventId: event._id }),
      Ticket.countDocuments({ eventId: event._id, status: 'cancelled' }),
      CheckIn.find({ eventId: event._id }).sort({ syncedAt: -1 }).limit(50),
    ]);

    const spotsLeft = event.capacity - event.registeredCount;

    return {
      event: {
        _id: event._id,
        title: event.title,
        capacity: event.capacity,
        registeredCount: event.registeredCount,
        checkedInCount: event.checkedInCount,
        waitingListCount: event.waitingList.length,
        spotsLeft,
        status: event.status,
      },
      stats: {
        totalTickets,
        activeTickets: event.registeredCount,
        cancelledTickets,
        checkedIn: event.checkedInCount,
        checkInRate: event.registeredCount > 0
          ? Math.round((event.checkedInCount / event.registeredCount) * 100)
          : 0,
      },
      recentCheckIns: checkIns,
    };
  }
}

export const dashboardService = new DashboardService();

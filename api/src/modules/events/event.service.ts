import { Types } from 'mongoose';
import { Event, IEvent } from './event.model.js';
import { Club } from '../clubs/club.model.js';
import { CreateEventInput, UpdateEventInput, EventQueryInput } from './event.schemas.js';
import { NotFoundError, ForbiddenError, AppError } from '../../utils/errors.js';
import { UserRole } from '../users/user.model.js';

export class EventService {
  async createEvent(input: CreateEventInput, userId: string, userRole: UserRole): Promise<IEvent> {
    const club = await Club.findById(input.clubId);
    if (!club) {
      throw new NotFoundError('Club');
    }

    // All organizers may create events in any verified club.
    if (userRole !== 'organizer' && userRole !== 'admin') {
      throw new ForbiddenError('Only organizers and admins can create events');
    }

    if (new Date(input.startDate) >= new Date(input.endDate)) {
      throw new AppError('INVALID_DATES', 'Start date must be before end date', 400);
    }

    const event = new Event({
      ...input,
      createdBy: new Types.ObjectId(userId),
      startDate: new Date(input.startDate),
      endDate: new Date(input.endDate),
      doorStaffIds: input.doorStaffIds?.map((id) => new Types.ObjectId(id)) || [],
    });

    return event.save();
  }

  async getEvents(query: EventQueryInput): Promise<{
    events: IEvent[];
    total: number;
    page: number;
    limit: number;
    totalPages: number;
  }> {
    const filter: Record<string, unknown> = {};

    if (query.clubId) {
      filter.clubId = new Types.ObjectId(query.clubId);
    }

    if (query.category) {
      filter.category = { $regex: new RegExp(`^${query.category.trim()}`, 'i') };
    }

    if (query.status) {
      filter.status = query.status;
    } else {
      filter.status = 'published';
    }

    if (query.upcomingOnly) {
      filter.startDate = { $gte: new Date() };
    }

    if (query.search) {
      // Use regex for search to avoid requiring text index (more compatible with test envs)
      filter.$or = [
        { title: { $regex: query.search, $options: 'i' } },
        { description: { $regex: query.search, $options: 'i' } },
        { venue: { $regex: query.search, $options: 'i' } },
      ];
    }

    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const skip = (page - 1) * limit;

    const [events, total] = await Promise.all([
      Event.find(filter)
        .populate('clubId', 'name logoUrl category')
        .sort({ startDate: 1 })
        .skip(skip)
        .limit(limit),
      Event.countDocuments(filter),
    ]);

    return {
      events,
      total,
      page,
      limit,
      totalPages: Math.ceil(total / limit),
    };
  }

  async getEventById(id: string): Promise<IEvent> {
    const event = await Event.findById(id)
      .populate('clubId', 'name logoUrl category ownerId')
      .populate('doorStaffIds', 'fullName email');
    if (!event) {
      throw new NotFoundError('Event');
    }
    return event;
  }

  async updateEvent(
    id: string,
    input: UpdateEventInput,
    userId: string,
    userRole: UserRole
  ): Promise<IEvent> {
    const event = await this.getEventById(id);
    const club = await Club.findById(event.clubId);

    if (!club) {
      throw new NotFoundError('Club');
    }

    const canManage =
      userRole === 'admin' ||
      club.ownerId.toString() === userId ||
      event.createdBy?.toString() === userId;
    if (!canManage) {
      throw new ForbiddenError('You can only update events you created or manage');
    }

    if (input.capacity !== undefined && input.capacity < event.registeredCount) {
      throw new AppError(
        'CAPACITY_TOO_LOW',
        `Cannot reduce capacity below currently registered count (${event.registeredCount})`,
        400
      );
    }

    if (input.startDate && input.endDate) {
      if (new Date(input.startDate) >= new Date(input.endDate)) {
        throw new AppError('INVALID_DATES', 'Start date must be before end date', 400);
      }
    }

    Object.assign(event, {
      ...input,
      ...(input.startDate ? { startDate: new Date(input.startDate) } : {}),
      ...(input.endDate ? { endDate: new Date(input.endDate) } : {}),
      ...(input.doorStaffIds
        ? { doorStaffIds: input.doorStaffIds.map((sid) => new Types.ObjectId(sid)) }
        : {}),
    });

    return event.save();
  }

  async deleteEvent(id: string, userId: string, userRole: UserRole): Promise<void> {
    const event = await this.getEventById(id);
    const club = await Club.findById(event.clubId);

    if (!club) {
      throw new NotFoundError('Club');
    }

    const canManage =
      userRole === 'admin' ||
      club.ownerId.toString() === userId ||
      event.createdBy?.toString() === userId;
    if (!canManage) {
      throw new ForbiddenError('You can only delete events you created or manage');
    }

    await Event.deleteOne({ _id: id });
  }
}

export const eventService = new EventService();

import { Types } from 'mongoose';
import { Club, IClub } from './club.model.js';
import { CreateClubInput, UpdateClubInput, ClubQueryInput } from './club.schemas.js';
import { NotFoundError, ForbiddenError, ConflictError } from '../../utils/errors.js';
import { UserRole } from '../users/user.model.js';

export class ClubService {
  async createClub(input: CreateClubInput, ownerId: string): Promise<IClub> {
    const existing = await Club.findOne({ name: input.name });
    if (existing) {
      throw new ConflictError('A club with this name already exists');
    }

    const club = new Club({
      ...input,
      ownerId: new Types.ObjectId(ownerId),
    });

    return club.save();
  }

  async getClubs(query: ClubQueryInput): Promise<{
    clubs: IClub[];
    total: number;
    page: number;
    limit: number;
    totalPages: number;
  }> {
    const filter: Record<string, unknown> = {};

    if (query.category) {
      filter.category = query.category;
    }

    if (query.search) {
      filter.name = { $regex: query.search, $options: 'i' };
    }

    const page = query.page ?? 1;
    const limit = query.limit ?? 20;
    const skip = (page - 1) * limit;

    const [clubs, total] = await Promise.all([
      Club.find(filter)
        .populate('ownerId', 'fullName email')
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(limit),
      Club.countDocuments(filter),
    ]);

    return {
      clubs,
      total,
      page,
      limit,
      totalPages: Math.ceil(total / limit),
    };
  }

  async getClubById(id: string): Promise<IClub> {
    const club = await Club.findById(id).populate('ownerId', 'fullName email');
    if (!club) {
      throw new NotFoundError('Club');
    }
    return club;
  }

  async updateClub(
    id: string,
    input: UpdateClubInput,
    userId: string,
    userRole: UserRole
  ): Promise<IClub> {
    const club = await this.getClubById(id);

    // Object-level authorization: owner or admin only
    const ownerIdStr = (club.ownerId as any)?._id
      ? (club.ownerId as any)._id.toString()
      : (club.ownerId ? (club.ownerId as any).toString() : '');
    if (ownerIdStr !== userId && userRole !== 'admin') {
      throw new ForbiddenError('You can only update your own club');
    }

    if (input.name && input.name !== club.name) {
      const existing = await Club.findOne({ name: input.name });
      if (existing) {
        throw new ConflictError('A club with this name already exists');
      }
    }

    Object.assign(club, input);
    return club.save();
  }

  async deleteClub(id: string, userId: string, userRole: UserRole): Promise<void> {
    const club = await this.getClubById(id);

    // Object-level authorization
    const ownerIdStr = (club.ownerId as any)?._id
      ? (club.ownerId as any)._id.toString()
      : (club.ownerId ? (club.ownerId as any).toString() : '');
    if (ownerIdStr !== userId && userRole !== 'admin') {
      throw new ForbiddenError('You can only delete your own club');
    }

    await Club.deleteOne({ _id: id });
  }
}

export const clubService = new ClubService();

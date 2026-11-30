import mongoose, { Document, Schema, Types } from 'mongoose';

export type EventStatus = 'draft' | 'published' | 'cancelled' | 'completed';

export interface IWaitingListEntry {
  userId: Types.ObjectId;
  joinedAt: Date;
}

export interface IEvent extends Document {
  _id: Types.ObjectId;
  clubId: Types.ObjectId;
  title: string;
  description: string;
  venue: string;
  category: string;
  startDate: Date;
  endDate: Date;
  capacity: number;
  registeredCount: number;
  checkedInCount: number;
  status: EventStatus;
  doorStaffIds: Types.ObjectId[];
  waitingList: IWaitingListEntry[];
  imageUrl?: string;
  galleryUrls?: string[];
  price?: number;
  organizerContact?: string;
  speakers?: string[];
  termsAndConditions?: string;
  createdAt: Date;
  updatedAt: Date;
  createdBy?: Types.ObjectId;
}

const waitingListSchema = new Schema<IWaitingListEntry>(
  {
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    joinedAt: { type: Date, default: Date.now },
  },
  { _id: false }
);

const eventSchema = new Schema<IEvent>(
  {
    clubId: {
      type: Schema.Types.ObjectId,
      ref: 'Club',
      required: true,
      index: true,
    },
    title: { type: String, required: true, trim: true },
    description: { type: String, required: true, trim: true },
    venue: { type: String, required: true, trim: true },
    category: { type: String, default: 'general', index: true },
    startDate: { type: Date, required: true, index: true },
    endDate: { type: Date, required: true },
    capacity: { type: Number, required: true, min: 1 },
    registeredCount: { type: Number, default: 0, min: 0 },
    checkedInCount: { type: Number, default: 0, min: 0 },
    status: {
      type: String,
      enum: ['draft', 'published', 'cancelled', 'completed'],
      default: 'published',
      index: true,
    },
    doorStaffIds: [{ type: Schema.Types.ObjectId, ref: 'User' }],
    waitingList: [waitingListSchema],
    imageUrl: { type: String },
    galleryUrls: [{ type: String }],
    price: { type: Number, default: 0 },
    organizerContact: { type: String },
    speakers: [{ type: String }],
    termsAndConditions: { type: String },
    createdBy: {
      type: Schema.Types.ObjectId,
      ref: 'User',
      required: false,
      index: true,
    },
  },
  {
    timestamps: true,
  }
);

// Compound index for browsing events feed (Requirement A10)
eventSchema.index({ startDate: 1, status: 1 });
eventSchema.index({ title: 'text', description: 'text', venue: 'text' });

export const Event = mongoose.model<IEvent>('Event', eventSchema);

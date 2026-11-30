import mongoose, { Document, Schema, Types } from 'mongoose';

export interface ICheckIn extends Document {
  _id: Types.ObjectId;
  ticketId: Types.ObjectId;
  eventId: Types.ObjectId;
  attendeeId: Types.ObjectId;
  verifiedById: Types.ObjectId;
  deviceTimestamp: Date;
  syncedAt: Date;
  isOfflineSync: boolean;
}

const checkInSchema = new Schema<ICheckIn>({
  ticketId: { type: Schema.Types.ObjectId, ref: 'Ticket', required: true, unique: true },
  eventId: { type: Schema.Types.ObjectId, ref: 'Event', required: true, index: true },
  attendeeId: { type: Schema.Types.ObjectId, ref: 'User', required: true, index: true },
  verifiedById: { type: Schema.Types.ObjectId, ref: 'User', required: true },
  deviceTimestamp: { type: Date, required: true },
  syncedAt: { type: Date, default: Date.now },
  isOfflineSync: { type: Boolean, default: false },
}, { timestamps: false });

checkInSchema.index({ eventId: 1, syncedAt: -1 });

export const CheckIn = mongoose.model<ICheckIn>('CheckIn', checkInSchema);

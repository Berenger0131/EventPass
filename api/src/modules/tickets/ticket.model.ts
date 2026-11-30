import mongoose, { Document, Schema, Types } from 'mongoose';

export type TicketStatus = 'issued' | 'used' | 'cancelled';

export interface ITicket extends Document {
  _id: Types.ObjectId;
  eventId: Types.ObjectId;
  userId: Types.ObjectId;
  ticketNumber: string;
  status: TicketStatus;
  qrPayload: string;
  signature: string;
  paymentMethod?:
    | 'mobile_money'
    | 'bank'
    | 'card'
    | 'wave'
    | 'orange_money'
    | 'mtn_momo'
    | 'moov_money'
    | 'apple_pay'
    | 'google_pay'
    | 'campus_desk'
    | 'cash';
  paymentReference?: string;
  createdAt: Date;
  updatedAt: Date;
}

const ticketSchema = new Schema<ITicket>(
  {
    eventId: {
      type: Schema.Types.ObjectId,
      ref: 'Event',
      required: true,
      index: true,
    },
    userId: {
      type: Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    ticketNumber: {
      type: String,
      required: true,
      unique: true,
      trim: true,
    },
    status: {
      type: String,
      enum: ['issued', 'used', 'cancelled'],
      default: 'issued',
      index: true,
    },
    qrPayload: { type: String, required: true },
    signature: { type: String, required: true },
    paymentMethod: {
      type: String,
      enum: [
        'mobile_money',
        'bank',
        'card',
        'wave',
        'orange_money',
        'mtn_momo',
        'moov_money',
        'apple_pay',
        'google_pay',
        'campus_desk',
        'cash',
      ],
    },
    paymentReference: { type: String, trim: true, select: false },
  },
  {
    timestamps: true,
  }
);

// Compound index: An attendee can only have one active ticket per event
ticketSchema.index({ eventId: 1, userId: 1 });

export const Ticket = mongoose.model<ITicket>('Ticket', ticketSchema);

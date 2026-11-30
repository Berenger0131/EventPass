import mongoose, { Document, Schema, Types } from 'mongoose';

export type ClubCategory = 'academic' | 'sports' | 'arts' | 'technology' | 'social';

export interface IClub extends Document {
  _id: Types.ObjectId;
  name: string;
  description: string;
  logoUrl?: string;
  category: ClubCategory;
  ownerId: Types.ObjectId;
  isVerified: boolean;
  createdAt: Date;
  updatedAt: Date;
}

const clubSchema = new Schema<IClub>(
  {
    name: {
      type: String,
      required: true,
      unique: true,
      trim: true,
      index: true,
    },
    description: { type: String, required: true, trim: true },
    logoUrl: { type: String },
    category: {
      type: String,
      enum: ['academic', 'sports', 'arts', 'technology', 'social'],
      default: 'social',
      index: true,
    },
    ownerId: {
      type: Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    isVerified: { type: Boolean, default: true },
  },
  {
    timestamps: true,
  }
);

export const Club = mongoose.model<IClub>('Club', clubSchema);

import mongoose from 'mongoose';
import { env } from './env.js';

export async function connectDatabase(uri?: string): Promise<typeof mongoose> {
  const dbUri = uri || env.MONGODB_URI;
  try {
    const conn = await mongoose.connect(dbUri);
    if (env.NODE_ENV !== 'test') {
      console.log(`MongoDB connected: ${conn.connection.host}`);
    }
    return conn;
  } catch (error) {
    console.error('MongoDB connection error:', error);
    process.exit(1);
  }
}

export async function disconnectDatabase(): Promise<void> {
  await mongoose.disconnect();
}

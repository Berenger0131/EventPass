import { z } from 'zod';

export const verifyCheckInSchema = z.object({
  qrPayload: z.string().min(1, 'QR payload is required'),
  deviceTimestamp: z.string().datetime({ message: 'Valid ISO 8601 timestamp required' }),
});
export type VerifyCheckInInput = z.infer<typeof verifyCheckInSchema>;

export const syncCheckInSchema = z.object({
  items: z.array(z.object({
    qrPayload: z.string().min(1),
    deviceTimestamp: z.string().datetime(),
  })).min(1).max(500),
});
export type SyncCheckInInput = z.infer<typeof syncCheckInSchema>;

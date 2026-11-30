import { z } from 'zod';

export const bookTicketSchema = z.object({
  paymentMethod: z
    .enum([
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
    ])
    .optional(),
  paymentReference: z.string().trim().max(100).optional(),
});

export type BookTicketInput = z.infer<typeof bookTicketSchema>;

export const ticketQuerySchema = z.object({
  status: z.enum(['issued', 'used', 'cancelled']).optional(),
  page: z.string().transform(Number).pipe(z.number().int().min(1)).optional().default('1'),
  limit: z.string().transform(Number).pipe(z.number().int().min(1).max(50)).optional().default('20'),
});
export type TicketQueryInput = z.infer<typeof ticketQuerySchema>;

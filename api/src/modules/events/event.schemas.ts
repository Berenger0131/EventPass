import { z } from 'zod';

export const createEventSchema = z.object({
  clubId: z.string().regex(/^[0-9a-fA-F]{24}$/, 'Invalid Club ID'),
  title: z.string().min(3, 'Title must be at least 3 characters').trim(),
  description: z.string().min(10, 'Description must be at least 10 characters').trim(),
  venue: z.string().min(2, 'Venue must be at least 2 characters').trim(),
  category: z.string().default('general'),
  startDate: z.string().datetime({ message: 'Invalid start date format (ISO 8601)' }),
  endDate: z.string().datetime({ message: 'Invalid end date format (ISO 8601)' }),
  capacity: z.number().int().min(1, 'Capacity must be at least 1'),
  doorStaffIds: z.array(z.string().regex(/^[0-9a-fA-F]{24}$/, 'Invalid User ID')).optional(),
  imageUrl: z.string().optional(),
  galleryUrls: z.array(z.string()).optional(),
  price: z.number().min(0).optional(),
  organizerContact: z.string().optional(),
  speakers: z.array(z.string()).optional(),
  termsAndConditions: z.string().optional(),
});

export const updateEventSchema = createEventSchema.partial().omit({ clubId: true });

export const eventQuerySchema = z.object({
  page: z.string().optional().transform((val) => (val ? Math.max(1, parseInt(val, 10)) : 1)),
  limit: z.string().optional().transform((val) => (val ? Math.min(50, Math.max(1, parseInt(val, 10))) : 20)),
  clubId: z.string().regex(/^[0-9a-fA-F]{24}$/, 'Invalid Club ID').optional(),
  category: z.string().optional(),
  status: z.enum(['draft', 'published', 'cancelled', 'completed']).optional(),
  search: z.string().optional(),
  upcomingOnly: z.string().optional().transform((val) => val === 'true'),
});

export const eventParamsSchema = z.object({
  id: z.string().regex(/^[0-9a-fA-F]{24}$/, 'Invalid Event ID'),
});

export type CreateEventInput = z.infer<typeof createEventSchema>;
export type UpdateEventInput = z.infer<typeof updateEventSchema>;
export type EventQueryInput = z.infer<typeof eventQuerySchema>;

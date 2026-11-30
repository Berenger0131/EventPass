import { z } from 'zod';

export const createClubSchema = z.object({
  name: z.string().min(2, 'Club name must be at least 2 characters').trim(),
  description: z.string().min(5, 'Description must be at least 5 characters').trim(),
  logoUrl: z.string().optional(),
  category: z.enum(['academic', 'sports', 'arts', 'technology', 'social']).default('social'),
  isVerified: z.boolean().optional(),
});

export const updateClubSchema = createClubSchema.partial().extend({
  isVerified: z.boolean().optional(),
});

export const clubQuerySchema = z.object({
  page: z.string().optional().transform((val) => (val ? Math.max(1, parseInt(val, 10)) : 1)),
  limit: z.string().optional().transform((val) => (val ? Math.min(50, Math.max(1, parseInt(val, 10))) : 20)),
  category: z.enum(['academic', 'sports', 'arts', 'technology', 'social']).optional(),
  search: z.string().optional(),
});

export const clubParamsSchema = z.object({
  id: z.string().regex(/^[0-9a-fA-F]{24}$/, 'Invalid Club ID'),
});

export type CreateClubInput = z.infer<typeof createClubSchema>;
export type UpdateClubInput = z.infer<typeof updateClubSchema>;
export type ClubQueryInput = z.infer<typeof clubQuerySchema>;

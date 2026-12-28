import * as z from "zod";

export const createLocationSchema = z.strictObject({
  name: z.string().trim().min(1).max(255),
  fk_address_id: z.number().int().positive(),
  ean_number: z.string().trim().regex(/^\d{13}$/).nullable().optional(),
  cvr_number: z.string().trim().regex(/^\d{8}$/),
  phone_number: z.string().trim().min(1).max(16),
  email: z.email().max(255),
});

export default createLocationSchema;

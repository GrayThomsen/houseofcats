import * as z from "zod";

export const createLocationSchema = z.strictObject({
  name: z.string().trim().min(1).max(255),
  fk_address_id: z.number().int().positive(),
  ean: z.string().trim().min(1).max(13),
  cvr_number: z.string().trim().min(8).max(8),
  phone_number: z.string().trim().min(1).max(16),
  email: z.string().trim().min(1).max(255),
});

export default createLocationSchema;

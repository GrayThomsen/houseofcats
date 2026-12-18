import * as z from "zod";

export const createStaffSchema = z.strictObject({
  first_name: z.string().trim().min(1).max(50),
  last_name: z.string().trim().min(1).max(50),
  phone_number: z.string().trim().min(1).max(11).nullable(),
  email: z.string().trim().email().max(255),
  img: z.string().nullable(),
  fk_location: z.number().int().positive(),
});

export default createStaffSchema;
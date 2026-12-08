import * as z from "zod";

export const createCustomerSchema = z.strictObject({
  first_name: z.string().trim().min(1).max(50),
  last_name: z.string().trim().min(1).max(50),
  phone_number: z.string().trim().min(1).max(11),
  email: z.string().trim().email().max(255),
  img: z.string().nullable(),
  fk_location_id: z.number().int().positive(),
});

export default createCustomerSchema;

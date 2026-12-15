import * as z from "zod";

export const updateCustomerSchema = z.strictObject({
  first_name: z.string().trim().min(1).max(255),
  last_name: z.string().trim().min(1).max(255),
  phone_number: z.string().trim().min(1).max(16),
  email: z.string().trim().email().max(255),
  birthday_date: z.coerce.date(),
});

export default updateCustomerSchema;

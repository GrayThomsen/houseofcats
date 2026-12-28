import * as z from "zod";
import createAddressSchema from "../address_schemas/createAddress.dto.js";

export const createCustomerSchema = z.strictObject({
  first_name: z.string().trim().min(1).max(255),
  last_name: z.string().trim().min(1).max(255),
  phone_number: z.string().trim().min(1).max(16),
  email: z.string().trim().email().max(255),
  birthday_date: z.coerce.date().refine(
    (birthdayDate) => birthdayDate <= new Date(),
    "Birthday date cannot be in the future.",
  ),
  address: createAddressSchema,
});

export default createCustomerSchema;

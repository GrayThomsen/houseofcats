import * as z from "zod";
import {createCustomerSchema} from "./createCustomer.dto.js";
import {createAddressSchema} from "../address_schemas/createAddress.dto.js";

export const updateCustomerSchema = createCustomerSchema
  .partial()
  .extend({
    birthday_date: z
      .unknown()
      .refine((value) => value !== null, "Birthday date cannot be null.")
      .pipe(createCustomerSchema.shape.birthday_date)
      .optional(),
    address: createAddressSchema.partial().optional(),
  })
  .refine(
    (customer) =>
      Object.keys(customer).some((key) => key !== "address") ||
      Object.keys(customer.address ?? {}).length > 0,
    "Provide at least one field to update.",
  );

export default updateCustomerSchema;

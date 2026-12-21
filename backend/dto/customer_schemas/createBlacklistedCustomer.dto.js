import * as z from "zod";

export const createBlacklistedCustomerSchema = z.strictObject({
  fk_customer_id: z.number().int().positive(),
  reason: z.string().nullable().optional(),
});

export default createBlacklistedCustomerSchema;

import * as z from "zod";

export const createAdoptionSchema = z.strictObject({
  fk_rescue_id: z.number().int().positive(),
  fk_customer_id: z.number().int().positive(),
  start_date: z.union([z.null(), z.coerce.date()]).optional(),
  paid_price: z.number().nullable().optional(),
});

export default createAdoptionSchema;
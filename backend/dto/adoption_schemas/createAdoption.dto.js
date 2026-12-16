import * as z from "zod";

export const createAdoptionSchema = z.strictObject({
  fk_rescue_id: z.number().int().positive(),
  fk_customer_id: z.number().int().positive(),
  adoption_date: z.coerce.date().nullable().optional(),
  paid_price: z.number().nullable().optional(),
});

export default createAdoptionSchema;
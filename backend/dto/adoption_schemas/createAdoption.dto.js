import * as z from "zod";

export const createAdoptionSchema = z.strictObject({
  adoption_date: z.coerce.date(),
  paid_price: z.number().nonnegative().multipleOf(0.01).nullable(),
  fk_rescue_id: z.number().int().positive(),
  fk_customer_id: z.number().int().positive(),
});

export default createAdoptionSchema;

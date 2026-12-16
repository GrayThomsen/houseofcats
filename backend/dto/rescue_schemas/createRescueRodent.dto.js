import * as z from "zod";

export const createRescueRodentSchema = z.strictObject({
  fk_rescue_id: z.number().int().positive(),
  chipped: z.boolean().nullable(),
  grooming: z.boolean().nullable(),
  outdoor: z.boolean().nullable(),
});

export default createRescueRodentSchema;

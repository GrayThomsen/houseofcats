import * as z from "zod";

export const createRescueRodentSchema = z.strictObject({
  fk_rescue_id: z.number().int().positive(),
  chipped: z.boolean(),
  grooming: z.boolean(),
  outdoor: z.boolean(),
});

export default createRescueRodentSchema;

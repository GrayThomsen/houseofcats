import * as z from "zod";

export const createRescueDogSchema = z.strictObject({
  fk_rescue_id: z.number().int().positive(),
  chipped: z.boolean().nullable(),
  grooming: z.boolean().nullable(),
  activity_level: z.string().trim().min(1).max(50).nullable(),
  living_space: z.string().trim().min(1).max(30).nullable(),
});

export default createRescueDogSchema;

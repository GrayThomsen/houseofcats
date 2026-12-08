import * as z from "zod";

export const createRescueDogSchema = z.strictObject({
  fk_rescue_id: z.number().int().positive(),
  chipped: z.boolean(),
  grooming: z.boolean(),
});

export default createRescueDogSchema;

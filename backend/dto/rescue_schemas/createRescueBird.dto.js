import * as z from "zod";

export const createRescueBirdSchema = z.strictObject({
  fk_rescue_id: z.number().int().positive(),
  outdoor: z.boolean().nullable(),
});

export default createRescueBirdSchema;

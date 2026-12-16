import * as z from "zod";

export const createRescueFishSchema = z.strictObject({
  fk_rescue_id: z.number().int().positive(),
  outdoor: z.boolean().nullable(),
});

export default createRescueFishSchema;

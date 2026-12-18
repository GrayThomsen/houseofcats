import * as z from "zod";

export const createSpeciesSchema = z.strictObject({
  name: z.string().trim().min(1),
});

export default createSpeciesSchema;

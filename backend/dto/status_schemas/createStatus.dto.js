import * as z from "zod";

export const createStatusSchema = z.strictObject({
  title: z.string().trim().min(1).max(255),
  made_for_fk_species_id: z.number().int().positive(),
});

export default createStatusSchema;

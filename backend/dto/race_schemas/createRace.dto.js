import * as z from "zod";

export const createRaceSchema = z.strictObject({
  name: z.string().trim().min(1),
  fk_species_id: z.number().int().positive(),
});

export default createRaceSchema;

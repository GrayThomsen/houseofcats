import * as z from "zod";

const createVaccineSchema = z.strictObject({
  title: z.string().trim().min(1).max(255),
  made_for_fk_species: z.number().int().positive(),
});

export default createVaccineSchema;

import * as z from "zod";

const createVaccineSchema = z.strictObject({
  title: z.string().trim().min(1).nullable(),
  made_for_fk_species: z.number().int().positive(),
});

export default createVaccineSchema;

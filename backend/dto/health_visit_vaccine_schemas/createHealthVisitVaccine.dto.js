import * as z from "zod";

const createHealthVisitVaccineSchema = z.strictObject({
  fk_vaccine_id: z.number().int().positive(),
});

export default createHealthVisitVaccineSchema;

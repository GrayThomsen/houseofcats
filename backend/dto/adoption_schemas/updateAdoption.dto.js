import * as z from "zod";

export const updateAdoptionSchema = z.strictObject({
  end_date: z.coerce.date().nullable().optional(),
  fk_status_id: z.coerce.number().int().positive().optional(),
}).refine((adoption) => Object.keys(adoption).length > 0, "At least one field must be provided.");

export default updateAdoptionSchema;

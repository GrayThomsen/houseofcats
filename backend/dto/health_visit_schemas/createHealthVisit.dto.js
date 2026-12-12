import * as z from "zod";

const createHealthVisitSchema = z.strictObject({
  fk_rescue_id: z.number().int().positive().nullable(),
  created_date: z.string().min(1),
  title: z.string().trim().min(1),
  note: z.string().nullable(),
  updated_date: z.string().min(1).nullable(),
});

export default createHealthVisitSchema;

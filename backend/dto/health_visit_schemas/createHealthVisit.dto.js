import * as z from "zod";

const createHealthVisitSchema = z.strictObject({
  fk_rescue_id: z.number().int().positive(),
  created_date: z.iso.date(),
  title: z.string().trim().min(1).max(255),
  note: z.string().nullable(),
});

export default createHealthVisitSchema;

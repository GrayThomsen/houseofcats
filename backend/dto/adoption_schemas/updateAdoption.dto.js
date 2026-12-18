import * as z from "zod";

export const updateAdoptionSchema = z.strictObject({
  end_date: z.coerce.date().nullable().optional(),
  //   ! remember to uncomment this
  //  fk_status: z.string().trim().min(1).optional(),
});

export default updateAdoptionSchema;

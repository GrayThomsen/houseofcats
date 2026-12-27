import * as z from "zod";

export const createAdoptionSchema = z.strictObject({
  start_date: z.iso.date(),
  end_date: z.iso.date().nullable(),
  paid_price: z.number().nonnegative().multipleOf(0.01).nullable(),
  fk_rescue_id: z.number().int().positive(),
  fk_customer_id: z.number().int().positive(),
  fk_status_id: z.number().int().positive(),
}).refine(
  ({start_date, end_date}) => end_date === null || end_date > start_date,
  {
    message: "End date must be after start date",
    path: ["end_date"],
  },
);

export default createAdoptionSchema;

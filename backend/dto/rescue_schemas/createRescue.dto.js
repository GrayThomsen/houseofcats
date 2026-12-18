import * as z from "zod";

export const createRescueSchema = z.strictObject({
  name: z.string().trim().min(1),
  arrival_date: z.union([z.string().min(1), z.date()]).pipe(z.coerce.date()),
  sex: z.string().trim().min(1),
  sterile: z.boolean().nullable(),
  img: z.string().nullable(),
  price: z.number().nullable(),
  weight: z.number().nullable(),
  color: z.string().trim().min(1),
  birthday_date: z.union([z.string().min(1), z.date()]).pipe(z.coerce.date()).nullable(),
  tame: z.boolean().nullable(),
  child_friendly: z.boolean().nullable(),
  other_animals: z.boolean().nullable(),
  fk_dependant_on_other_rescue_id: z.number().int().positive().nullable(),
  fk_race_id: z.number().int().positive(),
  fk_location_id: z.number().int().positive(),
  notes: z.string().nullable(),
  chipped: z.boolean().nullable().optional(),
  grooming: z.boolean().nullable().optional(),
  outdoor: z.boolean().nullable().optional(),
  activity_level: z.string().trim().min(1).max(50).nullable().optional(),
  living_space: z.string().trim().min(1).max(30).nullable().optional(),
});

export default createRescueSchema;

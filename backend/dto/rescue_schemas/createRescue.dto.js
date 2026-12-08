import * as z from "zod";

export const createRescueSchema = z.strictObject({
  name: z.string().trim().min(1).max(255),
  arrival_date: z.coerce.date(),
  sex: z.string().trim().min(1).max(20),
  sterile: z.boolean().nullable(),
  img: z.string().nullable(),
  price: z.number().nonnegative().multipleOf(0.01).nullable(),
  weight: z.number().nonnegative().multipleOf(0.01).nullable(),
  color: z.string().trim().min(1),
  birthday_date: z.coerce.date().nullable(),
  tame: z.boolean().nullable(),
  child_friendly: z.boolean().nullable(),
  other_animals: z.boolean().nullable(),
  fk_dependent_on_other_rescue_id: z.number().int().positive().nullable(),
  fk_race_id: z.number().int().positive().nullable(),
  fk_location_id: z.number().int().positive(),
  fk_status_id: z.number().int().positive(),
  notes: z.string().nullable(),
  chipped: z.boolean().optional(),
  grooming: z.boolean().optional(),
  outdoor: z.boolean().optional(),
  activity_level: z.string().trim().min(1).max(50).optional(),
  living_space: z.string().trim().min(1).max(30).optional(),
});

export default createRescueSchema;

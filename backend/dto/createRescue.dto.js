import * as z from "zod";

export const createRescueSchema = z.strictObject({
  name: z.string().trim().min(1).nullish(),
  arrival_date: z.date().trim().nullish(),
  sex: z.string().positive().nullish(),
  sterile: z.boolean().min(1).nullish(),
});

export default createRescueSchema;

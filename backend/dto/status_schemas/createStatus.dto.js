import * as z from "zod";

export const createStatusSchema = z.strictObject({
  title: z.string().trim().min(1),
});

export default createStatusSchema;

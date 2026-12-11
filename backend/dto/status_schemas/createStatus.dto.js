import * as z from "zod";

export const createStatusSchema = z.strictObject({
  title: z.string().trim().min(1).max(50),
});

export default createStatusSchema;

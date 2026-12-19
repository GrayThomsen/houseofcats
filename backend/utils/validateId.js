import * as z from "zod";

const idSchema = z.coerce.number().int().positive();

export const validateId = (rawId) => {
  const result = idSchema.safeParse(rawId);
  if (!result.success) {
    const error = new Error("ID must be a positive integer.");
    error.statusCode = 400;
    throw error;
  }
  return result.data;
};

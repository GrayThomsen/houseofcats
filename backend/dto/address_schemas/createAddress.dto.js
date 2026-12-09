import * as z from "zod";

export const createAddressSchema = z.strictObject({
 street: z.string().trim().min(1).max(255),
 house_number: z.string().trim().min(1).max(10),
 floor: z.string().trim().min(1).max(10).nullish(),
 door: z.string().trim().min(1).max(10).nullish(),
 post_code: z.string().trim().length(4),
 city: z.string().trim().min(1).max(100),
 country: z.string().trim().length(2),
});

export default createAddressSchema;

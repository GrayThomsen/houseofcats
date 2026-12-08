# Common Zod Methods

Zod schemas validate and transform data. Validation methods are called on a
schema, for example `z.string().trim().min(1)`.

## Types

| Method              | Description                                      | Example                          |
| ------------------- | ------------------------------------------------ | -------------------------------- |
| `z.string()`        | Accepts strings                                  | `z.string()`                     |
| `z.number()`        | Accepts numbers, excluding `NaN`                 | `z.number()`                     |
| `z.boolean()`       | Accepts booleans                                 | `z.boolean()`                    |
| `z.date()`          | Accepts `Date` objects                           | `z.date()`                       |
| `z.array(schema)`   | Accepts an array of the given item type          | `z.array(z.string())`            |
| `z.object(shape)`   | Accepts an object with known properties          | `z.object({ name: z.string() })` |
| `z.enum(values)`    | Accepts one of the listed string values          | `z.enum(["cat", "dog"])`         |
| `z.coerce.string()` | Converts the input to a string before validation | `z.coerce.string()`              |
| `z.coerce.number()` | Converts the input to a number before validation | `z.coerce.number()`              |

## Strings

```js
z.string()
  .trim() // Removes whitespace before and after the value
  .min(1) // Requires at least one character
  .max(100) // Allows at most 100 characters
  .email() // Requires a valid email format
  .url() // Requires a valid URL
  .includes("cat") // Requires the text to contain "cat"
  .startsWith("A") // Requires the text to start with "A"
  .endsWith(".com") // Requires the text to end with ".com"
  .regex(/^[A-Z]/) // Requires a match for the regular expression
  .toLowerCase(); // Converts the validated string to lowercase
```

For independent inputs, use only the methods that the field needs.

## Numbers

```js
z.number()
  .int() // Requires a whole number
  .positive() // Requires a value greater than zero
  .nonnegative() // Requires a value greater than or equal to zero
  .min(1) // Requires a value of at least 1
  .max(100) // Allows a value of at most 100
  .finite(); // Rejects Infinity and -Infinity
```

The integer form can also be written as `z.int()`.

## Dates

```js
z.date().min(new Date("2020-01-01")).max(new Date("2030-12-31"));
```

Use a date-coercing schema when the input is a string:

```js
z.coerce.date();
```

## Optional and Nullable Values

| Method            | Meaning                                       | Accepted values                     |
| ----------------- | --------------------------------------------- | ----------------------------------- |
| `.optional()`     | Property may be omitted                       | `undefined` is accepted             |
| `.nullable()`     | Value may be `null`                           | `null` is accepted                  |
| `.nullish()`      | Value may be omitted or `null`                | `null` and `undefined` are accepted |
| `.default(value)` | Uses a fallback when the input is `undefined` | Missing input receives `value`      |

```js
z.string().optional();
z.string().nullable();
z.string().nullish();
z.boolean().default(false);
```

## Arrays and Objects

```js
z.array(z.string()).min(1).max(10);

z.object({
  name: z.string().trim().min(1),
  age: z.number().int().nonnegative(),
});
```

Use `z.strictObject({...})` to reject unknown object properties.

## Custom Rules and Messages

```js
z.string().min(1, "Name is required");

z.string().refine((value) => value !== "admin", {
  message: "This name is not allowed",
});

z.object({
  password: z.string().min(8),
  confirmPassword: z.string(),
}).refine((data) => data.password === data.confirmPassword, {
  message: "Passwords do not match",
  path: ["confirmPassword"],
});
```

## Parsing

```js
const result = schema.safeParse(input);

if (!result.success) {
  console.error(result.error);
} else {
  console.log(result.data);
}
```

Use `schema.parse(input)` when an exception is desired for invalid input.
Use `schema.safeParse(input)` to handle validation without throwing.

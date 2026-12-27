# Zod-reference

Zod-skemaer validerer og transformerer inddata. Kald `.safeParse()` for at
kunne håndtere fejl som HTTP 400, og brug resultatets `data` efter godkendelse.

## Typer

| Metode | Formål |
| --- | --- |
| `z.string()` | Accepterer tekst. |
| `z.number()` | Accepterer tal, men ikke `NaN`. |
| `z.boolean()` | Accepterer sand/falsk. |
| `z.iso.date()` | Accepterer og kontrollerer datoer som `YYYY-MM-DD`. |
| `z.array(schema)` | Accepterer en liste af den givne type. |
| `z.strictObject(shape)` | Validerer kendte felter og afviser ukendte felter. |

## Tekst

```js
z.string().trim().min(1).max(255);
z.string().trim().email();
z.string().regex(/^\d{8}$/);
```

- `.trim()` fjerner mellemrum ved begyndelse og slutning.
- `.min()` og `.max()` begrænser længden.
- `.email()` kontrollerer e-mailformatet.
- `.regex()` anvender et præcist format.

## Tal

```js
z.number().int().positive();
z.number().nonnegative().max(99999999.99);
z.number().nonnegative().multipleOf(0.01);
```

ID'er skal være positive heltal. Beløb og vægte skal ligge inden for de
grænser, som svarer til databasens kolonner.

## Datoer

Brug `z.iso.date()` til PostgreSQL-datoer:

```js
z.iso.date();
z.iso.date().nullable();
```

Formatet er `YYYY-MM-DD`. Ugyldige kalenderdatoer afvises.

## Valgfri og nullable data

| Metode | Betydning |
| --- | --- |
| `.optional()` | Feltet må mangle. |
| `.nullable()` | Feltet accepterer `null`. |
| `.nullish()` | Feltet må både mangle og være `null`. |
| `.default(value)` | Angiver en værdi, når feltet mangler. |

## Egen regel

Brug `.refine()` eller `.superRefine()` til regler på tværs af felter:

```js
z.strictObject({
  start_date: z.iso.date(),
  end_date: z.iso.date().nullable(),
}).refine(
  ({start_date, end_date}) => end_date === null || end_date > start_date,
  {message: "Slutdatoen skal ligge efter startdatoen", path: ["end_date"]},
);
```

## Validering i controlleren

```js
const result = schema.safeParse(req.body);
if (!result.success) {
  const error = new Error(result.error.message);
  error.statusCode = 400;
  throw error;
}
return result.data;
```

Send altid den validerede `result.data` videre til service/repository.

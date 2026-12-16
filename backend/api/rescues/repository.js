import {pool} from "../../db.js";

const postgresErrorCodes = {
  foreignKeyViolation: "23503",
  stringDataRightTruncation: "22001",
  numericValueOutOfRange: "22003",
  invalidDatetimeFormat: "22007",
  datetimeFieldOverflow: "22008",
};

const invalidRescueDataErrors = new Set([
  postgresErrorCodes.foreignKeyViolation,
  postgresErrorCodes.stringDataRightTruncation,
  postgresErrorCodes.numericValueOutOfRange,
  postgresErrorCodes.invalidDatetimeFormat,
  postgresErrorCodes.datetimeFieldOverflow,
]);

const subtypeTables = [
  "rescue_cat",
  "rescue_dog",
  "rescue_rodent",
  "rescue_fish",
  "rescue_bird",
];

const subtypeFields = {
  cat: ["chipped", "grooming", "outdoor"],
  dog: ["chipped", "grooming", "activity_level", "living_space"],
  rodent: ["chipped", "grooming", "outdoor"],
  fish: ["outdoor"],
  bird: ["outdoor"],
};

const rescueSelect = /* SQL */ `
  SELECT r.*,
    races.name AS race,
    species.id AS species_id,
    species.name AS species,
    locations.name AS location,
    dependant.name AS dependant_on,
  CASE
  -- To JSONB: Convert the subtype row to a JSONB object and remove the foreign key field
  -- This allows us to store subtype-specific data as a JSONB object within the main rescue row
    WHEN c.fk_rescue_id IS NOT NULL THEN to_jsonb(c) - 'fk_rescue_id'
    WHEN d.fk_rescue_id IS NOT NULL THEN to_jsonb(d) - 'fk_rescue_id'
    WHEN rod.fk_rescue_id IS NOT NULL THEN to_jsonb(rod) - 'fk_rescue_id'
    WHEN f.fk_rescue_id IS NOT NULL THEN to_jsonb(f) - 'fk_rescue_id'
    WHEN b.fk_rescue_id IS NOT NULL THEN to_jsonb(b) - 'fk_rescue_id'
    ELSE '{}'::jsonb
  END AS subtype
  FROM rescues r
  LEFT JOIN rescue_cat c ON c.fk_rescue_id = r.id
  LEFT JOIN rescue_dog d ON d.fk_rescue_id = r.id
  LEFT JOIN rescue_rodent rod ON rod.fk_rescue_id = r.id
  LEFT JOIN rescue_fish f ON f.fk_rescue_id = r.id
  LEFT JOIN rescue_bird b ON b.fk_rescue_id = r.id
  JOIN races ON races.id = r.fk_race_id
  JOIN species ON species.id = races.fk_species_id
  LEFT JOIN locations ON locations.id = r.fk_location_id
  LEFT JOIN rescues dependant ON dependant.id = r.fk_dependant_on_other_rescue_id`;

const flattenRescue = ({
  subtype,
  fk_race_id,
  fk_location_id,
  fk_dependant_on_other_rescue_id,
  ...rescue
}) => ({...rescue, ...subtype});

export const getAllRescues = async ({
  search,
  speciesId,
  raceId,
  locationId,
}) => {
  const result = await pool.query(
    /*SQL */
    `${rescueSelect}
     WHERE ($1::text IS NULL OR EXISTS (
       SELECT 1
       FROM unnest(ARRAY[
         r.name,
         r.sex,
         r.color,
         r.notes,
         races.name,
         species.name,
         locations.name,
         dependant.name
       ]) AS field
       WHERE strpos(lower(field), lower($1)) > 0
     ))
     AND ($2::integer IS NULL OR species.id = $2)
     AND ($3::integer IS NULL OR races.id = $3)
     AND ($4::integer IS NULL OR r.fk_location_id = $4)
     ORDER BY r.id`,
    [
      search === undefined || search === "" ? null : search,
      speciesId ?? null,
      raceId ?? null,
      locationId ?? null,
    ],
  );

  return result.rows.map(flattenRescue);
};

export const getRescueById = async (id) => {
  const result = await pool.query(`${rescueSelect} WHERE r.id = $1 LIMIT 1`, [
    id,
  ]);
  return result.rows[0] ? flattenRescue(result.rows[0]) : undefined;
};

export const getSpeciesByRaceId = async (raceId) => {
  const result = await pool.query(
    /* SQL */
    `SELECT species.name
     FROM races
     JOIN species ON species.id = races.fk_species_id
     WHERE races.id = $1`,
    [raceId],
  );
  return result.rows[0]?.name;
};

const deleteRescueSubtypes = async (client, rescueId) => {
  for (const table of subtypeTables) {
    await client.query(`DELETE FROM ${table} WHERE fk_rescue_id = $1`, [
      rescueId,
    ]);
  }
};

const writeRescueSubtype = async (client, rescueId, subtype) => {
  if (!subtype) return;

  const fields = subtypeFields[subtype.type];
  if (!fields) {
    throw new Error(`Unknown rescue subtype: ${subtype.type}`);
  }

  const table = `rescue_${subtype.type}`;
  await client.query(
    /*SQL */
    `INSERT INTO ${table} (fk_rescue_id, ${fields.join(", ")})
     VALUES ($1, ${fields.map((_, index) => `$${index + 2}`).join(", ")})`,
    [rescueId, ...fields.map((field) => subtype.data[field] ?? null)],
  );
};

const writeRescue = async (data, subtype, id) => {
  const client = await pool.connect();

  try {
    await client.query("BEGIN");

    if (id !== undefined) {
      await deleteRescueSubtypes(client, id);
    }

    const values = [
      data.name,
      data.arrival_date,
      data.sex,
      data.sterile,
      data.img,
      data.price,
      data.weight,
      data.color,
      data.birthday_date,
      data.tame,
      data.child_friendly,
      data.other_animals,
      data.fk_dependant_on_other_rescue_id,
      data.fk_race_id,
      data.fk_location_id,
      data.notes,
    ];

    const result =
      id === undefined
        ? await client.query(
            /* SQL */
            `INSERT INTO rescues (
              name, arrival_date, sex, sterile, img, price, weight, color,
              birthday_date, tame, child_friendly, other_animals,
              fk_dependant_on_other_rescue_id, fk_race_id, fk_location_id, notes
            ) VALUES (
              $1, $2, $3, $4, $5, $6, $7, $8,
              $9, $10, $11, $12, $13, $14, $15, $16
            ) RETURNING *`,
            values,
          )
        : await client.query(
            /* SQL */
            `UPDATE rescues SET
              name = $1, arrival_date = $2, sex = $3, sterile = $4,
              img = $5, price = $6, weight = $7, color = $8,
              birthday_date = $9, tame = $10, child_friendly = $11,
              other_animals = $12, fk_dependant_on_other_rescue_id = $13,
              fk_race_id = $14, fk_location_id = $15, notes = $16
             WHERE id = $17
             RETURNING *`,
            [...values, id],
          );

    const rescue = result.rows[0];
    if (!rescue) {
      await client.query("COMMIT");
      return undefined;
    }

    await writeRescueSubtype(client, rescue.id, subtype);
    await client.query("COMMIT");
    return await getRescueById(rescue.id);
  } catch (error) {
    await client.query("ROLLBACK");
    if (invalidRescueDataErrors.has(error.code)) {
      error.statusCode = 400;
    }
    throw error;
  } finally {
    client.release();
  }
};

export const createRescue = (data, subtype) => writeRescue(data, subtype);

export const updateRescue = (id, data, subtype) =>
  writeRescue(data, subtype, id);

export const deleteRescue = async (id) => {
  try {
    const result = await pool.query(
      /* SQL */
      `DELETE FROM rescues WHERE id = $1 RETURNING id`,
      [id],
    );
    return result.rows[0];
  } catch (error) {
    if (error.code === postgresErrorCodes.foreignKeyViolation) {
      error.statusCode = 409;
      error.message = "Rescue is referenced by other records";
    }
    throw error;
  }
};

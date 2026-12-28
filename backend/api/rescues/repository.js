import {pool} from "../../db.js";
import {
  DATABASE_ERROR_TYPES,
  getDatabaseErrorType,
} from "../../errors/postgresErrors.js";

const invalidRescueDataErrors = new Set([
  "23503", // A rescue's race, location, or dependant reference is invalid.
  "22001", // A string exceeds the length allowed by its database column.
  "22003", // A numeric value exceeds the range allowed by its database column.
  "22007", // A date/time value has an invalid format.
  "22008", // A date/time value is outside PostgreSQL's supported range.
]);

const subtypeFields = {
  cat: ["chipped", "grooming", "outdoor"],
  dog: ["chipped", "grooming", "activity_level", "living_space"],
  rodent: ["chipped", "grooming", "outdoor"],
  fish: ["outdoor"],
  bird: ["outdoor"],
};
const subtypeTables = Object.keys(subtypeFields).map(
  (type) => `rescue_${type}`,
);
const rescueFields = [
  "name",
  "arrival_date",
  "sex",
  "sterile",
  "img",
  "price",
  "weight",
  "color",
  "birthday_date",
  "tame",
  "child_friendly",
  "other_animals",
  "fk_dependant_on_other_rescue_id",
  "fk_race_id",
  "fk_location_id",
  "notes",
];
const rescueSearchExpressions = {
  name: "r.name",
  sex: "r.sex",
  color: "r.color",
  notes: "r.notes",
  race: "races.name",
  species: "species.name",
  location: "locations.name",
  dependant: "dependant.name",
};

const rescueSelect = /* SQL */ `
  SELECT r.*,
    races.name AS race,
    species.id AS species_id,
    species.name AS species,
    locations.name AS location,
    dependant.name AS dependant_on,
    COALESCE(
      -- This goes through each subtype table and merges the JSONB representation, removing the foreign key to the rescue.
      -- If a subtype table has no entry for this rescue, it will contribute an empty JSONB object.
      to_jsonb(c) - 'fk_rescue_id',
      to_jsonb(d) - 'fk_rescue_id',
      to_jsonb(rod) - 'fk_rescue_id',
      to_jsonb(f) - 'fk_rescue_id',
      to_jsonb(b) - 'fk_rescue_id',
      '{}'::jsonb
    ) AS subtype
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
  searchFields,
  speciesId,
  raceId,
  locationId,
  page = 1,
  pageSize = 10,
}) => {
  const selectedSearchExpressions = (
    searchFields ?? Object.keys(rescueSearchExpressions)
  ).map((field) => rescueSearchExpressions[field]);
  const where = /* SQL */ `
    WHERE ($1::text IS NULL OR EXISTS (
       SELECT 1
       FROM unnest(ARRAY[
         ${selectedSearchExpressions.join(",\n         ")}
       ]) AS field
       WHERE field ILIKE '%' || $1 || '%'
     ))
     AND ($2::integer IS NULL OR species.id = $2)
     AND ($3::integer IS NULL OR races.id = $3)
     AND ($4::integer IS NULL OR r.fk_location_id = $4)`;
  const filterValues = [
    search === undefined || search === "" ? null : search,
    speciesId ?? null,
    raceId ?? null,
    locationId ?? null,
  ];
  const offset = (page - 1) * pageSize;

  const [countResult, result] = await Promise.all([
    pool.query(
      /* SQL */
      `SELECT COUNT(*)::integer AS total
       FROM rescues r
       JOIN races ON races.id = r.fk_race_id
       JOIN species ON species.id = races.fk_species_id
       LEFT JOIN locations ON locations.id = r.fk_location_id
       LEFT JOIN rescues dependant ON dependant.id = r.fk_dependant_on_other_rescue_id
       ${where}`,
      filterValues,
    ),
    pool.query(
      /* SQL */
      `${rescueSelect}
       ${where}
       ORDER BY r.id
       LIMIT $5 OFFSET $6`,
      [...filterValues, pageSize, offset],
    ),
  ]);

  const total = countResult.rows[0].total;
  return {
    rescues: result.rows.map(flattenRescue),
    pagination: {
      page,
      pageSize,
      total,
      totalPages: Math.ceil(total / pageSize),
    },
  };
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

const writeRescueRow = (client, data, id) => {
  const values = rescueFields.map((field) => data[field]);
  const query =
    id === undefined
      ? /* SQL */ `INSERT INTO rescues (${rescueFields.join(", ")})
         VALUES (${rescueFields.map((_, index) => `$${index + 1}`).join(", ")})
         RETURNING *`
      : /* SQL */ `UPDATE rescues SET
           ${rescueFields.map((field, index) => `${field} = $${index + 1}`).join(", ")}
         WHERE id = $${rescueFields.length + 1}
         RETURNING *`;

  return client.query(query, id === undefined ? values : [...values, id]);
};

const writeRescue = async (data, subtype, id) => {
  const client = await pool.connect();

  try {
    await client.query("BEGIN");

    if (id !== undefined) {
      await deleteRescueSubtypes(client, id);
    }

    const result = await writeRescueRow(client, data, id);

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
    if (
      [
        DATABASE_ERROR_TYPES.FOREIGN_KEY_VIOLATION,
        DATABASE_ERROR_TYPES.STRING_DATA_RIGHT_TRUNCATION,
        DATABASE_ERROR_TYPES.NUMERIC_VALUE_OUT_OF_RANGE,
        DATABASE_ERROR_TYPES.INVALID_DATETIME_FORMAT,
        DATABASE_ERROR_TYPES.DATETIME_FIELD_OVERFLOW,
      ].includes(getDatabaseErrorType(error))
    ) {
      error.statusCode = 400;
      error.message = "Invalid rescue data";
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
    if (
      getDatabaseErrorType(error) ===
      DATABASE_ERROR_TYPES.FOREIGN_KEY_VIOLATION
    ) {
      error.statusCode = 409;
      error.message = "Rescue is referenced by other records";
    }
    throw error;
  }
};

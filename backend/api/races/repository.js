import {pool} from "../../db.js";
import {
  DATABASE_ERROR_TYPES,
  getDatabaseErrorType,
} from "../../errors/postgresErrors.js";

const withDatabaseErrors = async (operation, deleting = false) => {
  try {
    return await operation();
  } catch (error) {
    const errorType = getDatabaseErrorType(error);
    if (errorType === DATABASE_ERROR_TYPES.FOREIGN_KEY_VIOLATION) {
      error.statusCode = deleting ? 409 : 400;
      error.message = deleting ? "Record is referenced by other records" : "Referenced record does not exist";
    } else if (errorType === DATABASE_ERROR_TYPES.UNIQUE_VIOLATION) {
      error.statusCode = 409;
      error.message = "Record already exists";
    } else if (
      [
        DATABASE_ERROR_TYPES.STRING_DATA_RIGHT_TRUNCATION,
        DATABASE_ERROR_TYPES.NUMERIC_VALUE_OUT_OF_RANGE,
      ].includes(errorType)
    ) {
      error.statusCode = 400;
      error.message = "Value is outside the database range";
    }
    throw error;
  }
};

export const getAllRaces = async (search) => {
  const result = await pool.query(
    "SELECT * FROM races WHERE $1::text IS NULL OR strpos(lower(name), lower($1)) > 0 ORDER BY id",
    [search || null],
  );
  return result.rows;
};

export const getRaceById = async (id) => {
  const result = await pool.query("SELECT * FROM races WHERE id = $1", [id]);
  return result.rows[0];
};

export const createRace = ({name, fk_species_id}) => withDatabaseErrors(async () => {
  const result = await pool.query(
    "INSERT INTO races (name, fk_species_id) VALUES ($1, $2) RETURNING *",
    [name, fk_species_id],
  );
  return result.rows[0];
});

export const updateRace = (id, {name, fk_species_id}) => withDatabaseErrors(async () => {
  const result = await pool.query(
    "UPDATE races SET name = $1, fk_species_id = $2 WHERE id = $3 RETURNING *",
    [name, fk_species_id, id],
  );
  return result.rows[0];
});

export const deleteRace = (id) => withDatabaseErrors(async () => {
  const result = await pool.query("DELETE FROM races WHERE id = $1 RETURNING id", [id]);
  return result.rows[0];
}, true);

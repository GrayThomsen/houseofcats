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

export const getAllSpecies = async (search) => {
  const result = await pool.query(
    /*SQL */
    `SELECT * FROM species WHERE $1::text IS NULL OR name ILIKE '%' || $1 || '%' ORDER BY id`,
    [search || null],
  );
  return result.rows;
};

export const getSpeciesById = async (id) => {
  const result = await pool.query(
    /*SQL */
    `SELECT * FROM species WHERE id = $1`,
    [id],
  );
  return result.rows[0];
};

export const createSpecies = ({name}) => withDatabaseErrors(async () => {
  const result = await pool.query(
    /*SQL */
    `INSERT INTO species (name) VALUES ($1) RETURNING *`,
    [name],
  );
  return result.rows[0];
});

export const updateSpecies = (id, {name}) => withDatabaseErrors(async () => {
  const result = await pool.query(
    /*SQL */
    `UPDATE species SET name = $1 WHERE id = $2 RETURNING *`,
    [name, id],
  );
  return result.rows[0];
});

export const deleteSpecies = (id) => withDatabaseErrors(async () => {
  const result = await pool.query(
    /*SQL */
    `DELETE FROM species WHERE id = $1 RETURNING id`,
    [id],
  );
  return result.rows[0];
}, true);

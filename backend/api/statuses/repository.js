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

export const getAllStatuses = async (search) => {
  const result = await pool.query(
    /*SQL */
    `SELECT * FROM statuses WHERE $1::text IS NULL OR title ILIKE '%' || $1 || '%' ORDER BY id`,
    [search || null],
  );
  return result.rows;
};

export const getStatusById = async (id) => {
  const result = await pool.query(
    /*SQL */
    `SELECT * FROM statuses WHERE id = $1`,
    [id],
  );
  return result.rows[0];
};

export const createStatus = ({title}) => withDatabaseErrors(async () => {
  const result = await pool.query(
    /*SQL */
    "INSERT INTO statuses (title) VALUES ($1) RETURNING *",
    [title],
  );
  return result.rows[0];
});

export const updateStatus = (id, {title}) => withDatabaseErrors(async () => {
  const result = await pool.query(
    /*SQL */
    "UPDATE statuses SET title = $1 WHERE id = $2 RETURNING *",
    [title, id],
  );
  return result.rows[0];
});

export const deleteStatus = (id) => withDatabaseErrors(async () => {
  const result = await pool.query(
    /*SQL */
    "DELETE FROM statuses WHERE id = $1 RETURNING id",
    [id],
  );
  return result.rows[0];
}, true);

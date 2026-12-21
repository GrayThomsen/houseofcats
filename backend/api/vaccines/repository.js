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

//End for Get All Vaccines
export const getAllVaccines = async (search, speciesId) => {
  const result = await pool.query(
    /* SQL */
    `
    -- Omit the filter when search is null; otherwise match the title case-insensitively.
    SELECT * FROM vaccines
     WHERE ($1::text IS NULL OR title ILIKE '%' || $1 || '%')
       AND ($2::integer IS NULL OR made_for_fk_species = $2)
     ORDER BY id`,
    [search || null, speciesId ?? null],
  );
  return result.rows;
};

// End for Get Vaccine By Id
export const getVaccineById = async (id) => {
  const result = await pool.query("SELECT * FROM vaccines WHERE id = $1", [id]);
  return result.rows[0];
};

export const createVaccine = ({title, made_for_fk_species}) => withDatabaseErrors(async () => {
  const result = await pool.query(
    /* SQL */
    `INSERT INTO vaccines (title, made_for_fk_species) VALUES ($1, $2) RETURNING *`,
    [title, made_for_fk_species],
  );
  return result.rows[0];
});

export const updateVaccine = (id, {title, made_for_fk_species}) => withDatabaseErrors(async () => {
  const result = await pool.query(
    /* SQL */
    `UPDATE vaccines SET title = $1, made_for_fk_species = $2 WHERE id = $3 RETURNING *`,
    [title, made_for_fk_species, id],
  );
  return result.rows[0];
});

export const deleteVaccine = (id) => withDatabaseErrors(async () => {
  const result = await pool.query(
    /* SQL */
    `DELETE FROM vaccines WHERE id = $1 RETURNING id`,
    [id],
  );
  return result.rows[0];
}, true);

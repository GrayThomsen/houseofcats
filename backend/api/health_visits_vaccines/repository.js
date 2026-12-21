import {pool} from "../../db.js";
import {
  DATABASE_ERROR_TYPES,
  getDatabaseErrorType,
} from "../../errors/postgresErrors.js";

const withDatabaseErrors = async (operation) => {
  try {
    return await operation();
  } catch (error) {
    const errorType = getDatabaseErrorType(error);
    if (errorType === DATABASE_ERROR_TYPES.FOREIGN_KEY_VIOLATION) {
      error.statusCode = 400;
      error.message = "Referenced record does not exist";
    } else if (errorType === DATABASE_ERROR_TYPES.UNIQUE_VIOLATION) {
      error.statusCode = 409;
      error.message = "Record already exists";
    } else if (
      [
        DATABASE_ERROR_TYPES.NUMERIC_VALUE_OUT_OF_RANGE,
        DATABASE_ERROR_TYPES.DATETIME_FIELD_OVERFLOW,
      ].includes(errorType)
    ) {
      error.statusCode = 400;
      error.message = "Value is outside the database range";
    }
    throw error;
  }
};

export const getVisitById = async (id) => {
  const result = await pool.query(
    "SELECT id FROM health_visits WHERE id = $1",
    [id],
  );
  return result.rows[0];
};

export const getVaccinesForVisit = async (id) => {
  const result = await pool.query(
    /*SQL */
    `SELECT vaccines.* FROM vaccines
     JOIN health_visits_vaccines ON health_visits_vaccines.fk_vaccine_id = vaccines.id
     WHERE health_visits_vaccines.fk_health_visit_id = $1 ORDER BY vaccines.id`,
    [id],
  );
  return result.rows;
};

export const addVaccineToVisit = (visitId, vaccineId) =>
  withDatabaseErrors(async () => {
    const result = await pool.query(
      /*SQL */
      `INSERT INTO health_visits_vaccines (fk_health_visit_id, fk_vaccine_id)
     VALUES ($1, $2) RETURNING *`,
      [visitId, vaccineId],
    );
    return result.rows[0];
  });

export const vaccineMatchesVisit = async (visitId, vaccineId) => {
  const result = await pool.query(
    /*SQL */
    `SELECT v.made_for_fk_species = races.fk_species_id AS matches
     FROM health_visits h
     JOIN rescues r ON r.id = h.fk_rescue_id
     JOIN races ON races.id = r.fk_race_id
     JOIN vaccines v ON v.id = $2
     WHERE h.id = $1`,
    [visitId, vaccineId],
  );
  return result.rows[0]?.matches;
};

export const removeVaccineFromVisit = async (visitId, vaccineId) => {
  const result = await pool.query(
    /*SQL */
    `DELETE FROM health_visits_vaccines WHERE fk_health_visit_id = $1 AND fk_vaccine_id = $2
     RETURNING fk_health_visit_id`,
    [visitId, vaccineId],
  );
  return result.rows[0];
};

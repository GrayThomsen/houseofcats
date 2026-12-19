import {pool} from "../../db.js";

// Notice the "to_char" for date formatting in the fields list
const fields = `id, fk_rescue_id,
  to_char(created_date, 'YYYY-MM-DD') AS created_date,
  title, note,
  to_char(updated_date, 'YYYY-MM-DD') AS updated_date`;

export const getAllHealthVisits = async (search, rescueId) => {
  const result = await pool.query(
    /*SQL */
    `SELECT ${fields} FROM health_visits
     WHERE ($1::text IS NULL OR title ILIKE '%' || $1 || '%' OR note ILIKE '%' || $1 || '%')
       AND ($2::integer IS NULL OR fk_rescue_id = $2)
     ORDER BY id`,
    [search || null, rescueId ?? null],
  );
  return result.rows;
};

export const getHealthVisitById = async (id) => {
  const result = await pool.query(
    /*SQL */
    `SELECT ${fields} FROM health_visits WHERE id = $1`,
    [id],
  );
  return result.rows[0];
};

export const createHealthVisit = async (data) => {
  const result = await pool.query(
    /*SQL */
    `INSERT INTO health_visits (fk_rescue_id, created_date, title, note)
     VALUES ($1, $2, $3, $4) RETURNING ${fields}`,
    [data.fk_rescue_id, data.created_date, data.title, data.note],
  );
  return result.rows[0];
};

export const updateHealthVisit = async (id, data) => {
  const result = await pool.query(
    /*SQL */
    `UPDATE health_visits SET fk_rescue_id = $1, created_date = $2, title = $3, note = $4
     WHERE id = $5 RETURNING ${fields}`,
    [data.fk_rescue_id, data.created_date, data.title, data.note, id],
  );
  return result.rows[0];
};

export const deleteHealthVisit = async (id) => {
  const result = await pool.query(
    /*SQL */
    "DELETE FROM health_visits WHERE id = $1 RETURNING id",
    [id],
  );
  return result.rows[0];
};

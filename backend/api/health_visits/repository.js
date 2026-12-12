import {pool} from "../../db.js";

const fields = `id, fk_rescue_id, replace(created_date::text, ' ', 'T') AS created_date,
  title, note, replace(updated_date::text, ' ', 'T') AS updated_date`;

export const getAllHealthVisits = async (search, rescueId) => {
  const result = await pool.query(
    `SELECT ${fields} FROM health_visits
     WHERE ($1::text IS NULL OR strpos(lower(title), lower($1)) > 0 OR strpos(lower(note), lower($1)) > 0)
       AND ($2::integer IS NULL OR fk_rescue_id = $2)
     ORDER BY id`,
    [search || null, rescueId ?? null],
  );
  return result.rows;
};

export const getHealthVisitById = async (id) => {
  const result = await pool.query(`SELECT ${fields} FROM health_visits WHERE id = $1`, [id]);
  return result.rows[0];
};

export const createHealthVisit = async (data) => {
  const result = await pool.query(
    `INSERT INTO health_visits (fk_rescue_id, created_date, title, note, updated_date)
     VALUES ($1, $2, $3, $4, $5) RETURNING ${fields}`,
    [data.fk_rescue_id, data.created_date, data.title, data.note, data.updated_date],
  );
  return result.rows[0];
};

export const updateHealthVisit = async (id, data) => {
  const result = await pool.query(
    `UPDATE health_visits SET fk_rescue_id = $1, created_date = $2, title = $3, note = $4, updated_date = $5
     WHERE id = $6 RETURNING ${fields}`,
    [data.fk_rescue_id, data.created_date, data.title, data.note, data.updated_date, id],
  );
  return result.rows[0];
};

export const deleteHealthVisit = async (id) => {
  const result = await pool.query("DELETE FROM health_visits WHERE id = $1 RETURNING id", [id]);
  return result.rows[0];
};

import {pool} from "../../db.js";

export const getAllStatuses = async (search) => {
  const result = await pool.query(
    "SELECT * FROM statuses WHERE $1::text IS NULL OR strpos(lower(title), lower($1)) > 0 ORDER BY id",
    [search || null],
  );
  return result.rows;
};

export const getStatusById = async (id) => {
  const result = await pool.query("SELECT * FROM statuses WHERE id = $1", [id]);
  return result.rows[0];
};

export const createStatus = async ({title}) => {
  const result = await pool.query("INSERT INTO statuses (title) VALUES ($1) RETURNING *", [title]);
  return result.rows[0];
};

export const updateStatus = async (id, {title}) => {
  const result = await pool.query("UPDATE statuses SET title = $1 WHERE id = $2 RETURNING *", [title, id]);
  return result.rows[0];
};

export const deleteStatus = async (id) => {
  const result = await pool.query("DELETE FROM statuses WHERE id = $1 RETURNING id", [id]);
  return result.rows[0];
};

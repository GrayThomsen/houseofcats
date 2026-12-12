import {pool} from "../../db.js";

export const getAllVaccines = async (search) => {
  const result = await pool.query(
    "SELECT * FROM vaccines WHERE $1::text IS NULL OR strpos(lower(title), lower($1)) > 0 ORDER BY id",
    [search || null],
  );
  return result.rows;
};

export const getVaccineById = async (id) => {
  const result = await pool.query("SELECT * FROM vaccines WHERE id = $1", [id]);
  return result.rows[0];
};

export const createVaccine = async ({title, made_for_fk_species}) => {
  const result = await pool.query(
    "INSERT INTO vaccines (title, made_for_fk_species) VALUES ($1, $2) RETURNING *",
    [title, made_for_fk_species],
  );
  return result.rows[0];
};

export const updateVaccine = async (id, {title, made_for_fk_species}) => {
  const result = await pool.query(
    "UPDATE vaccines SET title = $1, made_for_fk_species = $2 WHERE id = $3 RETURNING *",
    [title, made_for_fk_species, id],
  );
  return result.rows[0];
};

export const deleteVaccine = async (id) => {
  const result = await pool.query("DELETE FROM vaccines WHERE id = $1 RETURNING id", [id]);
  return result.rows[0];
};

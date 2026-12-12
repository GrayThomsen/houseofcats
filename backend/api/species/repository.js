import {pool} from "../../db.js";

export const getAllSpecies = async (search) => {
  const result = await pool.query(
    "SELECT * FROM species WHERE $1::text IS NULL OR strpos(lower(name), lower($1)) > 0 ORDER BY id",
    [search || null],
  );
  return result.rows;
};

export const getSpeciesById = async (id) => {
  const result = await pool.query("SELECT * FROM species WHERE id = $1", [id]);
  return result.rows[0];
};

export const createSpecies = async ({name}) => {
  const result = await pool.query("INSERT INTO species (name) VALUES ($1) RETURNING *", [name]);
  return result.rows[0];
};

export const updateSpecies = async (id, {name}) => {
  const result = await pool.query("UPDATE species SET name = $1 WHERE id = $2 RETURNING *", [name, id]);
  return result.rows[0];
};

export const deleteSpecies = async (id) => {
  const result = await pool.query("DELETE FROM species WHERE id = $1 RETURNING id", [id]);
  return result.rows[0];
};

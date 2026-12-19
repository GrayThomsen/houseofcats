import {pool} from "../../db.js";

export const getAllRaces = async (search, speciesId) => {
  const result = await pool.query(
    /*SQL */
    `SELECT * FROM races
     WHERE ($1::text IS NULL OR name ILIKE '%' || $1 || '%')
       AND ($2::integer IS NULL OR fk_species_id = $2)
     ORDER BY id`,
    [search || null, speciesId ?? null],
  );
  return result.rows;
};

export const getRaceById = async (id) => {
  const result = await pool.query(
    /*SQL */
    `SELECT * FROM races WHERE id = $1`,
    [id],
  );
  return result.rows[0];
};

export const createRace = async ({name, fk_species_id}) => {
  const result = await pool.query(
    /*SQL */
    "INSERT INTO races (name, fk_species_id) VALUES ($1, $2) RETURNING *",
    [name, fk_species_id],
  );
  return result.rows[0];
};

export const updateRace = async (id, {name, fk_species_id}) => {
  const result = await pool.query(
    /*SQL */
    `UPDATE races SET name = $1, fk_species_id = $2 WHERE id = $3 RETURNING *`,
    [name, fk_species_id, id],
  );
  return result.rows[0];
};

export const deleteRace = async (id) => {
  const result = await pool.query(
    /*SQL */
    `DELETE FROM races WHERE id = $1 RETURNING id`,
    [id],
  );
  return result.rows[0];
};

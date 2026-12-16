import {pool} from "../../db.js";

//End for Get All Vaccines
export const getAllVaccines = async (search, speciesId) => {
  const result = await pool.query(
    /* SQL */
    //Omit the filter when search is null; otherwise match the title case-insensitively.
    `SELECT * FROM vaccines
     WHERE ($1::text IS NULL OR strpos(lower(title), lower($1)) > 0)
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

// End for Create Vaccine
export const createVaccine = async ({title, made_for_fk_species}) => {
  const result = await pool.query(
    /* SQL */
    `INSERT INTO vaccines (title, made_for_fk_species) VALUES ($1, $2) RETURNING *`,
    [title, made_for_fk_species],
  );
  return result.rows[0];
};

// End for Update Vaccine
export const updateVaccine = async (id, {title, made_for_fk_species}) => {
  const result = await pool.query(
    /* SQL */
    `UPDATE vaccines SET title = $1, made_for_fk_species = $2 WHERE id = $3 RETURNING *`,
    [title, made_for_fk_species, id],
  );
  return result.rows[0];
};

// End for Delete Vaccine
export const deleteVaccine = async (id) => {
  const result = await pool.query(
    /* SQL */
    `DELETE FROM vaccines WHERE id = $1 RETURNING id`,
    [id],
  );
  return result.rows[0];
};

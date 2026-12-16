import { pool } from "../../db.js";

export const getAllAdoptions = async () => {
  const data = await pool.query(`SELECT
    a.adoption_date,
    a.adoption_end_date,
    r.id                 AS animal_id,
    r.name               AS rescue_name,
    ra.name              AS rescue_race,
    s.name               AS rescue_species,
    c.id                 AS customer_id,
    c.first_name AS customer_first_name,
     c.last_name as customer_last_name,
    ad.id                AS address_id,
    ad.street,
    ad.house_number,
    ad.floor,
    ad.door,
    ad.post_code,
    ad.city,
    ad.country,
    c.email              AS customer_email,
    c.phone_number       AS customer_phone_number
FROM public.adoptions AS a
JOIN public.rescues   AS r  ON r.id  = a.fk_rescue_id
JOIN public.races     AS ra ON ra.id = r.fk_race_id
JOIN public.species   AS s  ON s.id  = ra.fk_species_id
JOIN public.customers AS c  ON c.id  = a.fk_customer_id
JOIN public.addresses AS ad ON ad.id = c.fk_address_id;`);

  return data.rows;
};

export const getAdoptionById = async (id) => {
  const data = await pool.query(
    `SELECT
    a.adoption_date,
    a.adoption_end_date,
    r.id                 AS animal_id,
    r.name               AS rescue_name,
    ra.name              AS rescue_race,
    s.name               AS rescue_species,
    c.id                 AS customer_id,
    c.first_name AS customer_first_name,
     c.last_name as customer_last_name,
    ad.id                AS address_id,
    ad.street,
    ad.house_number,
    ad.floor,
    ad.door,
    ad.post_code,
    ad.city,
    ad.country,
    c.email              AS customer_email,
    c.phone_number       AS customer_phone_number
FROM public.adoptions AS a
JOIN public.rescues   AS r  ON r.id  = a.fk_rescue_id
JOIN public.races     AS ra ON ra.id = r.fk_race_id
JOIN public.species   AS s  ON s.id  = ra.fk_species_id
JOIN public.customers AS c  ON c.id  = a.fk_customer_id
JOIN public.addresses AS ad ON ad.id = c.fk_address_id where a.id = $1;`,
    [id],
  );
  return data.rows;
};

export const getAdoptionHistory = async (id) => {
  const data = await pool.query(
    `SELECT
    a.adoption_date,
    a.adoption_end_date,
    r.id                 AS animal_id,
    r.name               AS rescue_name,
    ra.name              AS rescue_race,
    s.name               AS rescue_species,
    c.id                 AS customer_id,
    c.first_name AS customer_first_name,
     c.last_name as customer_last_name,
    ad.id                AS address_id,
    ad.street,
    ad.house_number,
    ad.floor,
    ad.door,
    ad.post_code,
    ad.city,
    ad.country,
    c.email              AS customer_email,
    c.phone_number       AS customer_phone_number
FROM public.adoptions AS a
JOIN public.rescues   AS r  ON r.id  = a.fk_rescue_id
JOIN public.races     AS ra ON ra.id = r.fk_race_id
JOIN public.species   AS s  ON s.id  = ra.fk_species_id
JOIN public.customers AS c  ON c.id  = a.fk_customer_id
JOIN public.addresses AS ad ON ad.id = c.fk_address_id where r.id = $1;`,
    [id],
  );
  return data.rows;
};

export const hasActiveAdoption = async (rescueId) => {
  const data = await pool.query(
    `SELECT EXISTS (
       SELECT 1
       FROM public.adoptions
       WHERE fk_rescue_id = $1
         AND adoption_end_date IS NULL
     ) AS has_active_adoption`,
    [rescueId],
  );

  return data.rows[0].has_active_adoption;
};

export const createAdoption = async (adoption) => {
  const data = await pool.query(
    `INSERT INTO adoptions (fk_rescue_id, fk_customer_id, adoption_date, paid_price)
     VALUES ($1, $2, $3, $4)
     RETURNING *`,
    [adoption.fk_rescue_id, adoption.fk_customer_id, adoption.adoption_date, adoption.paid_price],
  );

  return data.rows[0];
};

export const deleteAdoption = async (id) => {
  const data = await pool.query(`DELETE FROM adoptions WHERE id = $1  RETURNING *`, [id]);
  return data.rows;
};

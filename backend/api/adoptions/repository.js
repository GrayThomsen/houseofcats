import {pool} from "../../db.js";

export const getAllAdoptions = async ({
  search,
  active,
  statusId,
  customerId,
}) => {
  const data = await pool.query(
    /* SQL */ `SELECT
    a.id                 AS adoption_id,
    a.start_date,
    a.end_date,
    a.paid_price,
    statuses.title       AS status,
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
JOIN public.statuses AS statuses ON statuses.id = a.fk_status_id
JOIN public.customers AS c  ON c.id  = a.fk_customer_id
JOIN public.addresses AS ad ON ad.id = c.fk_address_id
WHERE ($1::text IS NULL
  OR concat_ws(' ', c.first_name, c.last_name) ILIKE '%' || $1 || '%'
  OR c.email ILIKE '%' || $1 || '%'
  OR r.name ILIKE '%' || $1 || '%'
  OR ra.name ILIKE '%' || $1 || '%'
  OR s.name ILIKE '%' || $1 || '%'
  OR s.id::text ILIKE '%' || $1 || '%')
AND ($2::boolean IS NULL OR (a.end_date IS NULL) = $2)
AND ($3::integer IS NULL OR a.fk_status_id = $3)
AND ($4::integer IS NULL OR a.fk_customer_id = $4)`,
    [search || null, active ?? null, statusId ?? null, customerId ?? null],
  );

  return data.rows;
};

export const getAdoptionById = async (id) => {
  const data = await pool.query(
    /* SQL */ `SELECT
    a.id                 AS adoption_id,
    a.start_date,
    a.end_date,
    a.paid_price,
    statuses.title       AS status,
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
JOIN public.statuses AS statuses ON statuses.id = a.fk_status_id
JOIN public.customers AS c  ON c.id  = a.fk_customer_id
JOIN public.addresses AS ad ON ad.id = c.fk_address_id where a.id = $1;`,
    [id],
  );
  return data.rows;
};

export const getAdoptionHistory = async (id) => {
  const data = await pool.query(
    /* SQL */ `SELECT
    a.id                 AS adoption_id,
    a.start_date,
    a.end_date,
    a.paid_price,
    statuses.title       AS status,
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
JOIN public.statuses  AS statuses ON statuses.id = a.fk_status_id
JOIN public.customers AS c  ON c.id  = a.fk_customer_id
JOIN public.addresses AS ad ON ad.id = c.fk_address_id
WHERE r.id = $1
ORDER BY a.start_date DESC;`,
    [id],
  );
  return data.rows;
};

export const hasActiveAdoption = async (rescueId) => {
  const data = await pool.query(
    /* SQL */ `SELECT EXISTS (
       SELECT 1
       FROM public.adoptions
       WHERE fk_rescue_id = $1
         AND end_date IS NULL
     ) AS has_active_adoption`,
    [rescueId],
  );

  return data.rows[0].has_active_adoption;
};

export const getCustomerAge = async (customerId) => {
  const data = await pool.query(
    /* SQL */ `SELECT EXTRACT(YEAR FROM age(CURRENT_DATE, birthday_date))::int AS age
     FROM public.customers
     WHERE id = $1`,
    [customerId],
  );

  return data.rows[0]?.age;
};

export const hasRecentAdoption = async (customerId) => {
  const data = await pool.query(
    /* SQL */ `SELECT EXISTS (
       SELECT 1
       FROM public.adoptions
       WHERE fk_customer_id = $1
         AND start_date <= CURRENT_DATE
         AND start_date >= CURRENT_DATE - INTERVAL '6 months'
     ) AS has_recent_adoption`,
    [customerId],
  );

  return data.rows[0].has_recent_adoption;
};

export const customerHasAdoptedRescueCantWithOtherAnimals = async (
  customerId,
) => {
  const data = await pool.query(
    /* SQL */ `SELECT EXISTS (
       SELECT 1
       FROM public.adoptions AS a
       JOIN public.rescues AS r ON r.id = a.fk_rescue_id
       JOIN public.statuses AS s ON s.id = a.fk_status_id
       WHERE a.fk_customer_id = $1
         AND s.title ILIKE 'adopteret'
         AND s.end_date IS NULL
         AND r.other_animals = FALSE
     ) AS customer_has_adopted_rescue_cant_with_other_animals`,
    [customerId],
  );

  return data.rows[0].customer_has_adopted_rescue_cant_with_other_animals;
};

export const isCustomerBlacklisted = async (customerId) => {
  const data = await pool.query(
    /* SQL */ `SELECT EXISTS (
       SELECT 1
       FROM public.blacklist
       WHERE fk_customer_id = $1
     ) AS is_blacklisted`,
    [customerId],
  );

  return data.rows[0].is_blacklisted;
};

export const createAdoption = async (adoption) => {
  const data = await pool.query(
    /* SQL */ `INSERT INTO adoptions (fk_rescue_id, fk_customer_id, start_date, paid_price, fk_status_id)
     VALUES ($1, $2, COALESCE($3::date, CURRENT_DATE), $4, (SELECT id FROM public.statuses WHERE title = 'registreret'))
     RETURNING *`,
    [
      adoption.fk_rescue_id,
      adoption.fk_customer_id,
      adoption.start_date,
      adoption.paid_price,
    ],
  );

  return data.rows[0];
};

// update adoption works dynamicly based on which fields it recieves
export const updateAdoption = async (adoption) => {
  const assignments = [];
  const params = [adoption.id];

  if (adoption.end_date !== undefined) {
    params.push(adoption.end_date);
    assignments.push(`end_date=$${params.length}`);
  }

  if (adoption.fk_status_id !== undefined) {
    params.push(adoption.fk_status_id);
    assignments.push(`fk_status_id=$${params.length}`);
  }

  const data = await pool.query(
    /* SQL */ `UPDATE adoptions SET ${assignments.join(", ")} WHERE id=$1 RETURNING *`,
    params,
  );

  return data.rows[0];
};

export const deleteAdoption = async (id) => {
  const data = await pool.query(
    /* SQL */ `DELETE FROM adoptions WHERE id = $1  RETURNING *`,
    [id],
  );
  return data.rows;
};

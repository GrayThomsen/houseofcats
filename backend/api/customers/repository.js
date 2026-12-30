import {pool} from "../../db.js";

export const getAllCustomers = async ({
  search,
  under18,
  isBlacklisted,
  page = 1,
  pageSize = 9,
}) => {
  const offset = (page - 1) * pageSize;

  const where = /* SQL */ `
    FROM customers AS c
    JOIN addresses AS a ON c.fk_address_id = a.id
    LEFT JOIN blacklist AS b ON b.fk_customer_id = c.id
    WHERE ($1::text IS NULL
      OR concat_ws(' ', c.first_name, c.last_name) ILIKE '%' || $1 || '%'
      OR c.email ILIKE '%' || $1 || '%'
      OR c.phone_number ILIKE '%' || $1 || '%')
    AND ($2::boolean IS NULL
      OR (c.birthday_date > CURRENT_DATE - INTERVAL '18 years') = $2)
    AND ($3::boolean IS NULL
      OR (b.fk_customer_id IS NOT NULL) = $3)
  `;

  const filterValues = [search || null, under18 ?? null, isBlacklisted ?? null];

  const [countResult, data] = await Promise.all([
    pool.query(
      /* SQL */ `SELECT COUNT(*)::integer AS total ${where}`,
      filterValues,
    ),
    pool.query(
      /* SQL */ `SELECT
        c.id,
        c.first_name,
        c.last_name,
        c.phone_number,
        c.email,
        c.birthday_date,
        c.created_at_date,
        b.reason AS blacklist_reason,
        b.fk_customer_id IS NOT NULL AS is_blacklisted,
        jsonb_build_object(
          'street', a.street,
          'house_number', a.house_number,
          'floor', a.floor,
          'door', a.door,
          'post_code', a.post_code,
          'city', a.city,
          'country', a.country
        ) AS address
       ${where}
       ORDER BY c.id
       LIMIT $4 OFFSET $5`,
      [...filterValues, pageSize, offset],
    ),
  ]);

  const total = countResult.rows[0].total;

  return {
    customers: data.rows,
    pagination: {
      page,
      pageSize,
      total,
      totalPages: Math.ceil(total / pageSize),
    },
  };
};

export const createCustomer = async (customer) => {
  const {address} = customer;

  const data = await pool.query(
    /* SQL */ `WITH new_address AS (
      INSERT INTO addresses (street, house_number, floor, door, post_code, city, country)
      VALUES ($1, $2, $3, $4, $5, $6, $7)
      RETURNING id
    )
    INSERT INTO customers (first_name, last_name, phone_number, fk_address_id, email, birthday_date)
    SELECT $8, $9, $10, new_address.id, $11, $12
    FROM new_address
    RETURNING *`,
    [
      address.street,
      address.house_number,
      address.floor ?? null,
      address.door ?? null,
      address.post_code,
      address.city,
      address.country,
      customer.first_name,
      customer.last_name,
      customer.phone_number,
      customer.email,
      customer.birthday_date,
    ],
  );

  return data.rows;
};

export const getCustomerById = async (id) => {
  const data = await pool.query(
    /* SQL */ `SELECT c.*,
      b.fk_customer_id IS NOT NULL AS is_blacklisted,
      jsonb_build_object(
        'street', a.street,
        'house_number', a.house_number,
        'floor', a.floor,
        'door', a.door,
        'post_code', a.post_code,
        'city', a.city,
        'country', a.country
      ) AS address
    FROM customers AS c
    JOIN addresses AS a ON a.id = c.fk_address_id
    LEFT JOIN blacklist AS b ON b.fk_customer_id = c.id
    WHERE c.id = $1`,
    [id],
  );
  return data.rows;
};

export const deleteCustomer = async (id) => {
  const data = await pool.query(
    /* SQL */ `DELETE FROM customers WHERE id = $1  RETURNING *`,
    [id],
  );
  return data.rows;
};

export const updateCustomer = async (id, customer) => {
  const {address, ...fields} = customer;
  const data = await pool.query(
    /*SQL */
    `WITH updated_customer AS (
       UPDATE customers AS c
       SET first_name = CASE WHEN $2::jsonb ? 'first_name'
             THEN $2::jsonb->>'first_name' ELSE c.first_name END,
           last_name = CASE WHEN $2::jsonb ? 'last_name'
             THEN $2::jsonb->>'last_name' ELSE c.last_name END,
           phone_number = CASE WHEN $2::jsonb ? 'phone_number'
             THEN $2::jsonb->>'phone_number' ELSE c.phone_number END,
           email = CASE WHEN $2::jsonb ? 'email'
             THEN $2::jsonb->>'email' ELSE c.email END,
           birthday_date = CASE WHEN $2::jsonb ? 'birthday_date'
             THEN $4::date ELSE c.birthday_date END
       WHERE c.id = $1
         AND EXISTS (SELECT 1 FROM addresses AS a WHERE a.id = c.fk_address_id)
       RETURNING c.*
     ),
     updated_address AS (
       UPDATE addresses AS a
       SET street = CASE WHEN $3::jsonb ? 'street'
             THEN $3::jsonb->>'street' ELSE a.street END,
           house_number = CASE WHEN $3::jsonb ? 'house_number'
             THEN $3::jsonb->>'house_number' ELSE a.house_number END,
           floor = CASE WHEN $3::jsonb ? 'floor'
             THEN $3::jsonb->>'floor' ELSE a.floor END,
           door = CASE WHEN $3::jsonb ? 'door'
             THEN $3::jsonb->>'door' ELSE a.door END,
           post_code = CASE WHEN $3::jsonb ? 'post_code'
             THEN $3::jsonb->>'post_code' ELSE a.post_code END,
           city = CASE WHEN $3::jsonb ? 'city'
             THEN $3::jsonb->>'city' ELSE a.city END,
           country = CASE WHEN $3::jsonb ? 'country'
             THEN $3::jsonb->>'country' ELSE a.country END
       FROM updated_customer AS c
       WHERE a.id = c.fk_address_id
       RETURNING a.street, a.house_number, a.floor, a.door, a.post_code, a.city, a.country
     )
     SELECT c.*, jsonb_build_object(
       'street', a.street,
       'house_number', a.house_number,
       'floor', a.floor,
       'door', a.door,
       'post_code', a.post_code,
       'city', a.city,
       'country', a.country
     ) AS address
     FROM updated_customer AS c
     JOIN updated_address AS a ON TRUE`,
    [
      id,
      JSON.stringify(fields),
      JSON.stringify(address ?? {}),
      fields.birthday_date,
    ],
  );

  return data.rows;
};

import { pool } from "../../db.js";

export const getAllCustomers = async () => {
  const data = await pool.query(`SELECT
  c.id,
  c.first_name,
  c.last_name,
  c.phone_number,
  c.email,
  c.birthday_date,
  c.created_at_date,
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
JOIN addresses AS a ON c.fk_address_id = a.id;`);

  return data.rows;
};

export const createCustomer = async (customer) => {
  const { address } = customer;

  const data = await pool.query(
    `WITH new_address AS (
      INSERT INTO addresses (street, house_number, floor, door, post_code, city, country)
      VALUES ($1, $2, $3, $4, $5, $6, $7)
      RETURNING id
    )
    INSERT INTO customers (first_name, last_name, phone_number, fk_address_id, email, birthday_date)
    SELECT $8, $9, $10, new_address.id, $11, $12
    FROM new_address
    RETURNING *`,
    [address.street, address.house_number, address.floor ?? null, address.door ?? null, address.post_code, address.city, address.country, customer.first_name, customer.last_name, customer.phone_number, customer.email, customer.birthday_date],
  );

  return data.rows;
};

export const getCustomerById = async (id) => {
  const data = await pool.query(`SELECT * FROM customers WHERE id = $1`, [id]);
  return data.rows;
};

export const deleteCustomer = async (id) => {
  const data = await pool.query(`DELETE FROM customers WHERE id = $1  RETURNING *`, [id]);
  return data.rows;
};

// ! this dont take the address stuff into consideration
export const updateCustomer = async (id, customer) => {
  const data = await pool.query(
    `UPDATE customers
     SET first_name = $2,
         last_name = $3,
         phone_number = $4,
         email = $5,
         birthday_date = $6
     WHERE id = $1
     RETURNING *`,
    [id, customer.first_name, customer.last_name, customer.phone_number, customer.email, customer.birthday_date],
  );
  return data.rows;
};

// --- blacklist ----
export const getAllBlacklistedCustomers = async () => {
  const data = await pool.query(`SELECT c.first_name, c.last_name, b.created_at_date AS issue_date, b.reason FROM blacklist as b
JOIN customers AS c ON b.fk_customer_id = c.id`);
  return data.rows;
};

export const getBlacklistedCustomerById = async (id) => {
  const data = await pool.query(
    `SELECT c.first_name, c.last_name, b.created_at_date as issue_date, b.reason FROM blacklist as b
join customers as c on b.fk_customer_id = c.id where fk_customer_id = $1`,
    [id],
  );
  return data.rows;
};

export const createBlacklisted = async (blacklistedCustomer) => {
  const data = await pool.query(`INSERT INTO blacklist (fk_customer_id, created_at_date, reason) values ( $1 , default, $2) returning *`, [blacklistedCustomer.fk_customer_id, blacklistedCustomer.reason]);
  return data.rows;
};

export const removeBlacklist = async (id) => {
  const data = await pool.query(`DELETE FROM blacklist WHERE fk_customer_id = $1 RETURNING *`, [id]);
  return data.rows;
};

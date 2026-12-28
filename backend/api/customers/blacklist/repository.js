import { pool } from "../../../db.js";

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

export const customerExists = async (customerId) => {
  const data = await pool.query(
    `SELECT EXISTS (
       SELECT 1
       FROM public.customers
       WHERE id = $1
     ) AS customer_exists`,
    [customerId],
  );
  return data.rows[0].customer_exists;
};

export const isCustomerBlacklisted = async (customerId) => {
  const data = await pool.query(
    `SELECT EXISTS (
       SELECT 1
       FROM public.blacklist
       WHERE fk_customer_id = $1
     ) AS is_blacklisted`,
    [customerId],
  );
  return data.rows[0].is_blacklisted;
};

export const createBlacklisted = async (blacklistedCustomer) => {
  const data = await pool.query(
    `INSERT INTO blacklist (fk_customer_id, created_at_date, reason)
     VALUES ($1, default, $2)
     RETURNING *`,
    [blacklistedCustomer.fk_customer_id, blacklistedCustomer.reason ?? null],
  );
  return data.rows;
};

export const removeBlacklist = async (id) => {
  const data = await pool.query(`DELETE FROM blacklist WHERE fk_customer_id = $1 RETURNING *`, [id]);
  return data.rows;
};

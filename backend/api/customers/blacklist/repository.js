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

export const createBlacklisted = async (blacklistedCustomer) => {
  const data = await pool.query(`INSERT INTO blacklist (fk_customer_id, created_at_date, reason) values ( $1 , default, $2) returning *`, [blacklistedCustomer.fk_customer_id, blacklistedCustomer.reason]);
  return data.rows;
};

export const removeBlacklist = async (id) => {
  const data = await pool.query(`DELETE FROM blacklist WHERE fk_customer_id = $1 RETURNING *`, [id]);
  return data.rows;
};

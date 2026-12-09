import { pool } from "../../db.js";

export const getAllCustomers = async () => {
  const data = await pool.query(`SELECT * FROM customers`);

  return data.rows;
};

export const getCustomerById = async (id) => {
  const data = await pool.query(`SELECT * FROM customers WHERE id = $1`, [id]);
  return data;
};

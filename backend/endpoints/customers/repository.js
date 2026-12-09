import { pool } from "../../db.js";

export async function getAllCustomers() {
  const result = await pool.query(`SELECT * FROM customers`);

  return result.rows;
}

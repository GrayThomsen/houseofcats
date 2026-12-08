import { pool } from "../../db.js";

export const getAllRescues = async () => {
  const result = await pool.query("SELECT * FROM rescues");
  return result.rows;
};
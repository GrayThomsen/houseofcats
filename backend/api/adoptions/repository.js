import { pool } from "../../db.js";

export const getAllAdoptions = async () => {
  const data = await pool.query(`SELECT * FROM adoptions`);

  return data.rows;
};

import {pool} from "../../db.js";

export const getAllRescues = async () => {
  const result = await pool.query("SELECT * FROM rescues");
  return result.rows;
};

export const getRescueById = async (id) => {
  const result = await pool.query("SELECT * FROM rescues WHERE id = $1", [id]);
  return result.rows[0];
};

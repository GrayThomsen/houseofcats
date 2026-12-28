// Database
import { pool } from "../../db.js";

// GET all locations
export async function getAllLocations() {
  const result = await pool.query(/*sql*/ `SELECT * FROM locations`);
  return result.rows;
}

// GET specific location
export async function getLocationById(id) {
  const result = await pool.query(/*sql*/ `SELECT * FROM locations WHERE id = $1`, [id]);

  if (result.rowCount === 0) {
    return null;
  } else {
    return result.rows[0];
  }
}

// GET location staff
export async function getStaffByLocationId(locationId) {
  const result = await pool.query("SELECT * FROM staff WHERE fk_location_id = $1", [locationId]);

  return result.rows;
}

// GET location rescues
export async function getRescuesByLocationId(locationId) {
  const result = await pool.query("SELECT * FROM rescues WHERE fk_location_id = $1", [locationId]);

  return result.rows;
}

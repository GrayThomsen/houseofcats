// Database
import {pool} from "../../db.js";

// GET all staff
export async function getAllStaff({search, page = 1, pageSize = 9}) {
  const offset = (page - 1) * pageSize;

  const fromWhere = /* SQL */ `
    FROM staff
    JOIN roles ON roles.id = staff.fk_role_id
    JOIN locations ON locations.id = staff.fk_location_id
    WHERE (
      $1::text IS NULL
      OR staff.first_name ILIKE '%' || $1 || '%'
      OR staff.last_name ILIKE '%' || $1 || '%'
      OR roles.title ILIKE '%' || $1 || '%'
      OR locations.name ILIKE '%' || $1 || '%'
    )
  `;
    
  const filterValues = [search || null];

  const [countResult, data] = await Promise.all([
    pool.query(
      /* SQL */ `SELECT COUNT(*)::integer AS total ${fromWhere}`,
      filterValues,
    ),
    pool.query(
      /* SQL */ `SELECT staff.*,
        roles.title AS role_title,
        locations.name AS location_name
       ${fromWhere}
       ORDER BY staff.id
       LIMIT $2 OFFSET $3`,
      [...filterValues, pageSize, offset],
    ),
  ]);

  const total = countResult.rows[0].total;

  return {
    staff: data.rows,
    pagination: {
      page,
      pageSize,
      total,
      totalPages: Math.ceil(total / pageSize),
    },
  };
}

// GET specific staff
export async function getStaffById(id) {
  const result = await pool.query(/*sql*/ `SELECT * FROM staff WHERE id = $1`, [
    id,
  ]);

  if (result.rowCount === 0) {
    return null;
  } else {
    return result.rows[0];
  }
}

// GET staff roles
export async function getRolesByStaffId(staffId) {
  const result = await pool.query(
    /*sql*/ `
      SELECT roles.*
      FROM roles
      JOIN staff_roles ON roles.id = staff_roles.fk_role_id
      WHERE staff_roles.fk_staff_id = $1
    `,
    [staffId],
  );

  return result.rows;
}

// POST new staff
export async function createStaff(staff) {
  const result = await pool.query(
    /*sql*/ `
      INSERT INTO staff (first_name, last_name, phone_number, email, img, fk_role_id, fk_location_id)
      VALUES ($1, $2, $3, $4, $5, $6, $7)
      RETURNING *
    `,
    [
      staff.first_name,
      staff.last_name,
      staff.phone_number,
      staff.email,
      staff.img,
      staff.fk_role_id,
      staff.fk_location_id,
    ],
  );

  return result.rows[0];
}

// PUT update staff
export async function updateStaff(id, staff) {
  const result = await pool.query(
    /*sql*/ `
      UPDATE staff
      SET first_name = $1,
          last_name = $2,
          phone_number = $3,
          email = $4,
          img = $5,
          fk_role_id = $6,
          fk_location_id = $7
      WHERE id = $8
      RETURNING *
    `,
    [
      staff.first_name,
      staff.last_name,
      staff.phone_number,
      staff.email,
      staff.img,
      staff.fk_role_id,
      staff.fk_location_id,
      id,
    ],
  );

  if (result.rowCount === 0) {
    return null;
  } else {
    return result.rows[0];
  }
}

// DELETE staff
export async function deleteStaff(id) {
  const result = await pool.query(
    /*sql*/ `DELETE FROM staff WHERE id = $1 RETURNING *`,
    [id],
  );

  if (result.rowCount === 0) {
    return null;
  } else {
    return result.rows[0];
  }
}

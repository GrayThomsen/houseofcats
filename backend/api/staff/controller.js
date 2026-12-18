import * as repository from "./repository.js";
import createStaffSchema from "../../dto/staff_schemas/createStaff.dto.js";

// GET all staff
export const getStaff = async (req, res) => {
  const staff = await repository.getAllStaff();
  console.log("staff:", staff);
  return res.status(200).json(staff);
};

// GET specific staff
export const getStaffById = async (req, res) => {
  const staff = await repository.getStaffById(req.params.id);

  if (staff) {
    return res.status(200).json(staff);
  }

  return res.status(404).json({ error: "Staff not found." });
};

// GET staff roles
export const getStaffRoles = async (req, res) => {
  const roles = await repository.getRolesByStaffId(req.params.id);
  return res.status(200).json(roles);
};

// POST new staff
export const createStaff = async (req, res) => {
  const staff = createStaffSchema.parse(req.body);
  const createdStaff = await repository.createStaff(staff);
  return res.status(201).json(createdStaff);
};

// PUT update staff
export const updateStaff = async (req, res) => {
  const staff = await repository.updateStaff(req.params.id, req.body);

  if (staff) {
    return res.status(200).json(staff);
  }

  return res.status(404).json({ error: "Staff not found." });
};

// DELETE staff
export const deleteStaff = async (req, res) => {
  const staff = await repository.deleteStaff(req.params.id);

  if (staff) {
    return res.status(200).json(staff);
  }

  return res.status(404).json({ error: "Staff not found." });
};

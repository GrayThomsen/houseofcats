import * as service from "./service.js";
import createStaffSchema from "../../dto/staff_schemas/createStaff.dto.js";

const parseStaff = (body) => {
  const result = createStaffSchema.safeParse(body);
  if (!result.success) {
    const error = new Error(result.error.message);
    error.statusCode = 400;
    throw error;
  }
  return result.data;
};

// GET all staff
export const getStaff = async (req, res) => {
  const staff = await service.getAllStaff();
  console.log("staff:", staff);
  return res.status(200).json(staff);
};

// GET specific staff
export const getStaffById = async (req, res) => {
  const staff = await service.getStaffById(req.params.id);

  if (staff) {
    return res.status(200).json(staff);
  }

  return res.status(404).json({error: "Staff not found."});
};

// GET staff roles
export const getStaffRoles = async (req, res) => {
  const roles = await service.getRolesByStaffId(req.params.id);
  return res.status(200).json(roles);
};

// POST new staff
export const createStaff = async (req, res) => {
  const staff = parseStaff(req.body);
  const createdStaff = await service.createStaff(staff);
  return res.status(201).json(createdStaff);
};

// PUT update staff
export const updateStaff = async (req, res) => {
  const staff = await service.updateStaff(
    req.params.id,
    parseStaff(req.body),
  );

  if (staff) {
    return res.status(200).json(staff);
  }

  return res.status(404).json({error: "Staff not found."});
};

// DELETE staff
export const deleteStaff = async (req, res) => {
  const staff = await service.deleteStaff(req.params.id);

  if (staff) {
    return res.status(200).json(staff);
  }

  return res.status(404).json({error: "Staff not found."});
};

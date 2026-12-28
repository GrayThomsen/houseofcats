import createStaffSchema from "../../dto/staff_schemas/createStaff.dto.js";
import * as service from "./service.js";

const parseStaffBody = (body) => {
  const result = createStaffSchema.safeParse(body);

  if (!result.success) {
    const error = new Error(result.error.message);
    error.statusCode = 400;
    throw error;
  }

  return result.data;
};

const requireStaff = (staff) => {
  if (!staff) {
    const error = new Error("Staff not found");
    error.statusCode = 404;
    throw error;
  }

  return staff;
};

// GET all staff
export const getAllStaff = async (req, res) => {
  res.json(await service.getAllStaff());
};

// GET specific staff
export const getStaffById = async (req, res) => {
  res.json(requireStaff(await service.getStaffById(req.params.id)));
};

// GET staff roles
export const getStaffRoles = async (req, res) => {
  requireStaff(await service.getStaffById(req.params.id));
  const roles = await service.getRolesByStaffId(req.params.id);
  res.json(roles);
};

// POST new staff
export const createStaff = async (req, res) => {
  const staff = parseStaffBody(req.body);
  const createdStaff = await service.createStaff(staff);
  res.status(201).json(createdStaff);
};

// PUT update staff
export const updateStaff = async (req, res) => {
  const staff = parseStaffBody(req.body);
  const updatedStaff = requireStaff(await service.updateStaff(req.params.id, staff));
  res.json(updatedStaff);
};

// DELETE staff
export const deleteStaff = async (req, res) => {
  requireStaff(await service.deleteStaff(req.params.id));
  res.status(204).end();
};

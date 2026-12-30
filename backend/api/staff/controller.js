import createStaffSchema from "../../dto/staff_schemas/createStaff.dto.js";
import * as service from "./service.js";

const parsePositiveInteger = (name, value, defaultValue, max) => {
  if (value === undefined) return defaultValue;

  if (typeof value !== "string" || !/^\d+$/.test(value) || Number(value) < 1 || Number(value) > max) {
    const error = new Error(`${name} must be a positive integer no greater than ${max}`);
    error.statusCode = 400;
    throw error;
  }

  return Number(value);
};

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
  const { search, page, page_size } = req.query;

  if (search !== undefined && typeof search !== "string") {
    const error = new Error("Search must be a string");
    error.statusCode = 400;
    throw error;
  }

  res.status(200).json(
    await service.getAllStaff({
      search: search?.trim() || null,
      page: parsePositiveInteger("Page", page, 1, 2147483647),
      pageSize: parsePositiveInteger("Page size", page_size, 9, 100),
    }),
  );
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

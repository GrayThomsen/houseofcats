import * as service from "./service.js";
import { validateId } from "../../utils/validateId.js";
import createAdoptionSchema from "../../dto/adoption_schemas/createAdoption.dto.js";
import updateAdoptionSchema from "../../dto/adoption_schemas/updateAdoption.dto.js";

const parseBooleanFilter = (name, value) => {
  if (value === undefined) {
    return undefined;
  }

  if (value !== "true" && value !== "false") {
    const error = new Error(`${name} must be true or false`);
    error.statusCode = 400;
    throw error;
  }

  return value === "true";
};

const parsePositiveIntegerFilter = (name, value) => {
  if (value === undefined) {
    return undefined;
  }

  if (
    typeof value !== "string" ||
    !/^\d+$/.test(value) ||
    !Number.isSafeInteger(Number(value)) ||
    Number(value) < 1
  ) {
    const error = new Error(`${name} must be a positive integer`);
    error.statusCode = 400;
    throw error;
  }

  return Number(value);
};

// get all adoptions
export const getAllAdoptions = async (req, res) => {
  const { search, active, status_id, customer_id } = req.query;
  if (search !== undefined && typeof search !== "string") {
    const error = new Error("Search must be a string");
    error.statusCode = 400;
    throw error;
  }

  const all = await service.getAllAdoptions({
    search,
    active: parseBooleanFilter("active", active),
    statusId: parsePositiveIntegerFilter("status_id", status_id),
    customerId: parsePositiveIntegerFilter("customer_id", customer_id),
  });
  return res.status(200).json(all);
};

//get adoption by id
export const getAdoptionById = async (req, res) => {
  const id = validateId(req.params.id);
  const adoption = await service.getAdoptionById(id);
  // errorhandling
  if (adoption.length === 0) {
    const error = new Error("Adoption not found.");
    error.statusCode = 404;
    throw error;
  }
  return res.status(200).json(adoption);
};

// get adoption history by rescue id
export const getAdoptionHistory = async (req, res) => {
  const id = validateId(req.params.rescue_id);
  const adoptionHistory = await service.getAdoptionHistory(id);
  // ! missing errorhandling
  return res.status(200).json(adoptionHistory);
};

// create new adoption
export const createAdoption = async (req, res) => {
  const result = createAdoptionSchema.safeParse(req.body);
  if (!result.success) {
    const error = new Error(result.error.message);
    error.statusCode = 400;
    throw error;
  }
  const createdResult = await service.createAdoption(result.data);
  return res.status(201).json(createdResult);
};
// delete adoption by id
export const deleteAdoption = async (req, res) => {
  const id = validateId(req.params.id);
  const deletedAdoption = await service.deleteAdoption(id);
  // errorhandling
  if (deletedAdoption.length === 0) {
    const error = new Error("Adoption not found.");
    error.statusCode = 404;
    throw error;
  }
  return res.status(200).json(deletedAdoption);
};

// update adoption by id
export const updateAdoption = async (req, res) => {
  const id = validateId(req.params.id);
  const result = updateAdoptionSchema.safeParse(req.body);
  if (!result.success) {
    const error = new Error(result.error.message);
    error.statusCode = 400;
    throw error;
  }
  // update adoption by id
  const updatedAdoption = await service.updateAdoption({ ...result.data, id });
  if (!updatedAdoption) {
    const error = new Error("Adoption not found.");
    error.statusCode = 404;
    throw error;
  }
  return res.status(200).json(updatedAdoption);
};

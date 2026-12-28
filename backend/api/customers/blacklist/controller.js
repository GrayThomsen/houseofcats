import * as service from "./service.js";
import { createBlacklistedCustomerSchema } from "../../../dto/customer_schemas/createBlacklistedCustomer.dto.js";

const parseBlacklistedCustomer = (body) => {
  const result = createBlacklistedCustomerSchema.safeParse(body);
  if (!result.success) {
    const error = new Error(result.error.message);
    error.statusCode = 400;
    throw error;
  }
  return result.data;
};
import { validateId } from "../../../utils/validateId.js";

export const getAllBlacklistedCustomers = async (req, res) => {
  const all = await service.getAllBlacklistedCustomers();
  return res.status(200).json(all);
};

export const getBlacklistedCustomerById = async (req, res) => {
  const id = validateId(req.params.id);
  const single = await service.getBlacklistedCustomerById(id);
  // if there is no customer with chosen ID:
  if (single.length === 0) {
    const error = new Error("blacklisted customer not found.");
    error.statusCode = 404;
    throw error;
  }

  return res.status(200).json(single);
};

export const createBlacklisted = async (req, res) => {
  const blacklistedCustomer = parseBlacklistedCustomer(req.body);
  const createdResult = await repository.createBlacklisted(blacklistedCustomer);

  // ! check if customer already blacklisted

  // ! check if customer exist
  const result = createBlacklistedCustomerSchema.safeParse(req.body);
  if (!result.success) {
    const error = new Error(result.error.message);
    error.statusCode = 400;
    throw error;
  }

  const createdResult = await service.createBlacklisted(result.data);
  return res.status(201).json(createdResult);
};

export const removeBlacklist = async (req, res) => {
  const id = validateId(req.params.id);
  const deletion = await service.removeBlacklist(id);
  if (deletion.length === 0) {
    const error = new Error("Blacklisted customer not found.");
    error.statusCode = 404;
    throw error;
  }
  return res.status(200).json(deletion);
};

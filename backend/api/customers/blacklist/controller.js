import * as repository from "./repository.js";
import { createBlacklistedCustomerSchema } from "../../../dto/customer_schemas/createBlacklistedCustomer.dto.js";
import { validateId } from "../../../utils/validateId.js";

export const getAllBlacklistedCustomers = async (req, res) => {
  const all = await repository.getAllBlacklistedCustomers();
  return res.status(200).json(all);
};

export const getBlacklistedCustomerById = async (req, res) => {
  const id = validateId(req.params.id);
  const single = await repository.getBlacklistedCustomerById(id);
  // if there is no customer with chosen ID:
  if (single.length === 0) {
    const error = new Error("blacklisted customer not found.");
    error.statusCode = 404;
    throw error;
  }

  return res.status(200).json(single);
};

export const createBlacklisted = async (req, res) => {
  const blacklistedCustomer = createBlacklistedCustomerSchema.safeParse(req.body);
  const createdResult = await repository.createBlacklisted(blacklistedCustomer);

  // ! check if customer already blacklisted

  // ! check if customer exist
  return res.status(201).json(createdResult);
};

export const removeBlacklist = async (req, res) => {
  const id = validateId(req.params.id);
  const deletion = await repository.removeBlacklist(id);
  return res.status(200).json(deletion);
};

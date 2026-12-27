import * as repository from "./repository.js";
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

export const getAllBlacklistedCustomers = async (req, res) => {
  const all = await repository.getAllBlacklistedCustomers();
  return res.status(200).json(all);
};

export const getBlacklistedCustomerById = async (req, res) => {
  const id = req.params.id;
  const single = await repository.getBlacklistedCustomerById(id);
  // if there is no customer with chosen ID:
  if (single.rowCount === 0) {
    // !if there is no customer with chosen ID, throw error
    // ! this doesnt currently work.
    throw new httperror(404, "Customer not found");
  }
  return res.status(200).json(single);
};

export const createBlacklisted = async (req, res) => {
  const blacklistedCustomer = parseBlacklistedCustomer(req.body);
  const createdResult = await repository.createBlacklisted(blacklistedCustomer);

  // ! check if customer already blacklisted

  // ! check if customer exist
  return res.status(201).json(createdResult);
};

export const removeBlacklist = async (req, res) => {
  const id = req.params.id;
  const deletion = await repository.removeBlacklist(id);
  return res.status(200).json(deletion);
};

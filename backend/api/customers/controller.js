import * as repository from "./repository.js";
import { createCustomerSchema } from "../../dto/customer_schemas/createCustomer.dto.js";
import { createBlacklistedCustomerSchema } from "../../dto/customer_schemas/createBlacklistedCustomer.dto.js";
// get all customers
export const getAllCustomers = async (req, res) => {
  const all = await repository.getAllCustomers();
  return res.status(200).json(all);
};

export const createCustomer = async (req, res) => {
  const customer = createCustomerSchema.parse(req.body);

  const createdResult = await repository.createCustomer(customer);
  return res.status(201).json(createdResult);
};

// get customer by id
export const getCustomerById = async (req, res) => {
  const id = req.params.id;
  const single = await repository.getCustomerById(id);

  // if there is no customer with chosen ID:
  if (single.rowCount === 0) {
    // ! im not compleatly sure how the errorhandler is working
    // ! this is not working and just to illustrate what i want it to do.
    throw new httperror(404, "Customer not found");
  }
  return res.status(200).json(single.rows[0]);
};

export const deleteCustomer = async (req, res) => {
  const id = req.params.id;
  const deletion = await repository.deleteCustomer(id);

  //TODO: send error if there isnt any customer with chosen id
  // "no customer with chosen id"
  return res.status(200).json(deletion);
};

// export const updateCustomer = async (req, res) => {
//   const id = req.params.id;
//   const customer = req.body;
//   const updatedCustomer = await repository.updateCustomer(id, customer);
//   return res.status(200).json(updatedCustomer);
// };

// --- blacklist ----
export const getAllBlacklistedCustomers = async (req, res) => {
  const all = await repository.getAllBlacklistedCustomers();
  return res.status(200).json(all);
};

export const getBlacklistedCustomerById = async (req, res) => {
  const id = req.params.id;
  const single = await repository.getBlacklistedCustomerById(id);
  // if there is no customer with chosen ID:
  if (single.rowCount === 0) {
    // ! im not compleatly sure how the errorhandler is working
    // ! this is not working and just to illustrate what i want it to do.
    throw new httperror(404, "Customer not found");
  }
  return res.status(200).json(single);
};

export const createBlacklisted = async (req, res) => {
  const blacklistedCustomer = createBlacklistedCustomerSchema.parse(req.body);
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

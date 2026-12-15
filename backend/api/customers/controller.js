import * as repository from "./repository.js";
import { createCustomerSchema } from "../../dto/customer_schemas/createCustomer.dto.js";
import { updateCustomerSchema } from "../../dto/customer_schemas/updateCustomer.dto.js";

// helper function to make sure the id is a positive integer
const validateId = (rawId) => {
  const id = Number(rawId);
  if (!Number.isInteger(id) || id < 1) {
    const error = new Error("ID must be a positive integer.");
    error.statusCode = 400;
    throw error;
  }
  return id;
};

// get all customers
export const getAllCustomers = async (req, res) => {
  const all = await repository.getAllCustomers();
  return res.status(200).json(all);
};

// create new customer
export const createCustomer = async (req, res) => {
  const result = createCustomerSchema.safeParse(req.body);

  if (!result.success) {
    const error = new Error(result.error.message);
    error.statusCode = 400;
    throw error;
  }

  const createdResult = await repository.createCustomer(result.data);
  return res.status(201).json(createdResult);
};

// get customer by id
export const getCustomerById = async (req, res) => {
  const id = validateId(req.params.id);
  const customer = await repository.getCustomerById(id);
  // errorhandling
  if (customer.length === 0) {
    const error = new Error("Customer not found.");
    error.statusCode = 404;
    throw error;
  }

  return res.status(200).json(customer);
};

export const deleteCustomer = async (req, res) => {
  const id = validateId(req.params.id);
  const deletedCustomer = await repository.deleteCustomer(id);
  // errorhandling

  if (deletedCustomer.length === 0) {
    const error = new Error("Customer not found.");
    error.statusCode = 404;
    throw error;
  }

  return res.status(200).json(deletedCustomer);
};

export const updateCustomer = async (req, res) => {
  const id = validateId(req.params.id);
  const result = updateCustomerSchema.safeParse(req.body);

  if (!result.success) {
    const error = new Error(result.error.message);
    error.statusCode = 400;
    throw error;
  }

  const updatedCustomer = await repository.updateCustomer(id, result.data);

  if (updatedCustomer.length === 0) {
    const error = new Error("Customer not found.");
    error.statusCode = 404;
    throw error;
  }

  return res.status(200).json(updatedCustomer);
};

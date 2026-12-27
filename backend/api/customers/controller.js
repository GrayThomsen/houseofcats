import * as service from "./service.js";
import { createCustomerSchema } from "../../dto/customer_schemas/createCustomer.dto.js";
import { updateCustomerSchema } from "../../dto/customer_schemas/updateCustomer.dto.js";
import { validateId } from "../../utils/validateId.js";

// get all customers
export const getAllCustomers = async (req, res) => {
  const { search } = req.query;
  if (search !== undefined && typeof search !== "string") {
    const error = new Error("Search must be a string");
    error.statusCode = 400;
    throw error;
  }

  const all = await service.getAllCustomers(search);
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

  const createdResult = await service.createCustomer(result.data);
  return res.status(201).json(createdResult);
};

// get customer by id
export const getCustomerById = async (req, res) => {
  const id = validateId(req.params.id);
  const customer = await service.getCustomerById(id);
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
  const deletedCustomer = await service.deleteCustomer(id);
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

  const updatedCustomer = await service.updateCustomer(id, result.data);

  if (updatedCustomer.length === 0) {
    const error = new Error("Customer not found.");
    error.statusCode = 404;
    throw error;
  }

  return res.status(200).json(updatedCustomer);
};

// todo: add filter functionality for customers, to filter blacklisted customers ect.

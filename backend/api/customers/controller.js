import * as service from "./service.js";
import { createCustomerSchema } from "../../dto/customer_schemas/createCustomer.dto.js";
import { updateCustomerSchema } from "../../dto/customer_schemas/updateCustomer.dto.js";
import { validateId } from "../../utils/validateId.js";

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

const parsePositiveInteger = (name, value, defaultValue, max) => {
  if (value === undefined) return defaultValue;
  if (!/^\d+$/.test(value) || Number(value) < 1 || Number(value) > max) {
    const error = new Error(`${name} must be a positive integer${max ? ` no greater than ${max}` : ""}`);
    error.statusCode = 400;
    throw error;
  }
  return Number(value);
};

// get all customers
export const getAllCustomers = async (req, res) => {
  const { search, under_18, is_blacklisted, page, page_size } = req.query;
  if (search !== undefined && typeof search !== "string") {
    const error = new Error("Search must be a string");
    error.statusCode = 400;
    throw error;
  }
  const pagination = {
    page: parsePositiveInteger("Page", page, 1, 2147483647),
    pageSize: parsePositiveInteger("Page size", page_size, 9, 100),
  };

  const all = await service.getAllCustomers({
    search,
    under18: parseBooleanFilter("under_18", under_18),
    isBlacklisted: parseBooleanFilter("is_blacklisted", is_blacklisted),
    ...pagination,
  });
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

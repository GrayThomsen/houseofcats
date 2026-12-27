import * as repository from "./repository.js";
import { DATABASE_ERROR_TYPES, getDatabaseErrorType } from "../../../errors/postgresErrors.js";

export const getAllBlacklistedCustomers = async () => repository.getAllBlacklistedCustomers();

export const getBlacklistedCustomerById = async (id) => repository.getBlacklistedCustomerById(id);

export const createBlacklisted = async (blacklistedCustomer) => {
  const customerExists = await repository.customerExists(blacklistedCustomer.fk_customer_id);

  if (!customerExists) {
    const error = new Error("Customer not found.");
    error.statusCode = 404;
    throw error;
  }

  const isAlreadyBlacklisted = await repository.isCustomerBlacklisted(blacklistedCustomer.fk_customer_id);

  if (isAlreadyBlacklisted) {
    const error = new Error("Customer is already blacklisted.");
    error.statusCode = 409;
    throw error;
  }

  try {
    return await repository.createBlacklisted(blacklistedCustomer);
  } catch (error) {
    const errorType = getDatabaseErrorType(error);
    if (errorType === DATABASE_ERROR_TYPES.UNIQUE_VIOLATION) {
      const duplicateError = new Error("Customer is already blacklisted.");
      duplicateError.statusCode = 409;
      throw duplicateError;
    }

    if (errorType === DATABASE_ERROR_TYPES.FOREIGN_KEY_VIOLATION) {
      const missingCustomerError = new Error("Customer not found.");
      missingCustomerError.statusCode = 404;
      throw missingCustomerError;
    }

    throw error;
  }
};

export const removeBlacklist = async (id) => repository.removeBlacklist(id);

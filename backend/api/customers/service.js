import * as repository from "./repository.js";

export const getAllCustomers = async (filters) => repository.getAllCustomers(filters);

export const createCustomer = async (customer) => repository.createCustomer(customer);

export const getCustomerById = async (id) => repository.getCustomerById(id);

export const deleteCustomer = async (id) => repository.deleteCustomer(id);

export const updateCustomer = async (id, customer) => repository.updateCustomer(id, customer);

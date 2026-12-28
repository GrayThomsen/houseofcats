import * as repository from "./repository.js";

export const getAllAdoptions = async (filters) => repository.getAllAdoptions(filters);

export const getAdoptionById = async (adoption) => repository.getAdoptionById(adoption);

export const getAdoptionHistory = async (adoption) => repository.getAdoptionHistory(adoption);

export const createAdoption = async (adoption) => {
  const hasActiveAdoption = await repository.hasActiveAdoption(adoption.fk_rescue_id);
  const customerAge = await repository.getCustomerAge(adoption.fk_customer_id);
  const hasRecentAdoption = await repository.hasRecentAdoption(adoption.fk_customer_id);
  const isCustomerBlacklisted = await repository.isCustomerBlacklisted(adoption.fk_customer_id);

  //! not possible with current database
  //* [EMIL] an animal can not be adopted by a customer that doesnt live up to the requirements: other animals, kids, living space ect. Do it as part of the pop-up.


  // the customer must not be blacklisted to adopt an animal
  if (isCustomerBlacklisted) {
    const error = new Error("Customer is blacklisted and cannot adopt an animal.");
    error.statusCode = 403;
    error.message = "Customer is blacklisted and cannot adopt an animal.";
    throw error;
  }

  // a customer must wait six months between adoptions
  if (hasRecentAdoption) {
    const error = new Error("Customer has adopted an animal in the last 6 months.");
    error.statusCode = 409;
    error.message = "Customer has adopted an animal in the last 6 months.";
    throw error;
  }
  // todo
  //* [EMIL] if customer has previusly adopted an animal that is marked "cant live with other animals". they will not be allowed to adopt more animals.

  //* [EMIL] if customer has previusly adopted an animal, and now tries to adopt an animal that cant live with other animals, the adoption wont go trough.

  // the customer must be at least 18 years old to adopt an animal
  if (customerAge < 18) {
    const error = new Error("Customer must be at least 18 years old.");
    error.statusCode = 400;
    error.message = "Customer must be at least 18 years old.";
    throw error;
  }

  // checks if the animal has already have an active adoption
  if (hasActiveAdoption) {
    const error = new Error("This rescue already adopted.");
    error.statusCode = 409;
    error.message = "This rescue already adopted.";
    throw error;
  }

  return repository.createAdoption(adoption);
};

export const deleteAdoption = async (adoption) => repository.deleteAdoption(adoption);

export const updateAdoption = async (adoption) => repository.updateAdoption(adoption);

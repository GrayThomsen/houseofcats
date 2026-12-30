import * as repository from "./repository.js";

export const getAllAdoptions = async (filters) =>
  repository.getAllAdoptions(filters);

export const getAdoptionById = async (adoption) =>
  repository.getAdoptionById(adoption);

export const getAdoptionHistory = async (adoption) =>
  repository.getAdoptionHistory(adoption);

export const createAdoption = async (adoption) => {
  const hasActiveAdoption = await repository.hasActiveAdoption(
    adoption.fk_rescue_id,
  );
  const customerAge = await repository.getCustomerAge(adoption.fk_customer_id);
  const hasRecentAdoption = await repository.hasRecentAdoption(
    adoption.fk_customer_id,
  );
  const isCustomerBlacklisted = await repository.isCustomerBlacklisted(
    adoption.fk_customer_id,
  );
  const customerHasAdoptedRescueCantWithOtherAnimals =
    await repository.customerHasAdoptedRescueCantWithOtherAnimals(
      adoption.fk_customer_id,
    );

  //! not possible with current database
  //* [EMIL] an animal can not be adopted by a customer that doesnt live up to the requirements: other animals, kids, living space ect. Do it as part of the pop-up.

  // the customer must not be blacklisted to adopt an animal
  if (isCustomerBlacklisted) {
    const error = new Error(
      "Kunden er sortlistet og kan ikke adoptere et dyr.",
    );
    error.statusCode = 403;
    error.message = "Kunden er sortlistet og kan ikke adoptere et dyr.";
    throw error;
  }

  // a customer must wait six months between adoptions
  if (hasRecentAdoption) {
    const error = new Error(
      "Kunden har adopteret et dyr inden for de sidste 6 måneder.",
    );
    error.statusCode = 409;
    error.message =
      "Kunden har adopteret et dyr inden for de sidste 6 måneder.";
    throw error;
  }
  // a customer with an adopted animal that cannot live with other animals
  // cannot adopt an additional animal
  if (customerHasAdoptedRescueCantWithOtherAnimals) {
    const error = new Error(
      "Kunden har adopteret et dyr, der ikke kan bo sammen med andre dyr.",
    );
    error.statusCode = 409;
    error.message =
      "Kunden har adopteret et dyr, der ikke kan bo sammen med andre dyr.";
    throw error;
  }

  // the customer must be at least 18 years old to adopt an animal
  if (customerAge < 18) {
    const error = new Error("Kunde skal være mindst 18 år gammel.");
    error.statusCode = 400;
    error.message = "Kunde skal være mindst 18 år gammel.";
    throw error;
  }

  // checks if the animal has already have an active adoption
  if (hasActiveAdoption) {
    const error = new Error("Dette dyr er allerede adopteret.");
    error.statusCode = 409;
    error.message = "Dette dyr er allerede adopteret.";
    throw error;
  }

  return repository.createAdoption(adoption);
};

export const deleteAdoption = async (adoption) =>
  repository.deleteAdoption(adoption);

export const updateAdoption = async (adoption) =>
  repository.updateAdoption(adoption);

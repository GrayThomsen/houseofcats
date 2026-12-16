import * as repository from "./repository.js";

const withDatabaseErrors = async (operation, deleting = false) => {
  try {
    return await operation();
  } catch (error) {
    if (error.code === "23503") {
      error.statusCode = deleting ? 409 : 400;
      error.message = deleting
        ? "Record is referenced by other records"
        : "Referenced record does not exist";
    } else if (error.code === "23505") {
      error.statusCode = 409;
      error.message = "Record already exists";
    } else if (error.code === "22001" || error.code === "22003") {
      error.statusCode = 400;
      error.message = "Value is outside the database range";
    }
    throw error;
  }
};

export const getAllVaccines = (search, speciesId) => repository.getAllVaccines(search, speciesId);
export const getVaccineById = (id) => repository.getVaccineById(id);
export const createVaccine = (data) =>
  withDatabaseErrors(() => repository.createVaccine(data));
export const updateVaccine = (id, data) =>
  withDatabaseErrors(() => repository.updateVaccine(id, data));
export const deleteVaccine = (id) =>
  withDatabaseErrors(() => repository.deleteVaccine(id), true);

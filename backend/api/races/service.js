import * as repository from "./repository.js";

const withDatabaseErrors = async (operation, deleting = false) => {
  try {
    return await operation();
  } catch (error) {
    if (error.code === "23503") {
      error.statusCode = deleting ? 409 : 400;
      error.message = deleting ? "Record is referenced by other records" : "Referenced record does not exist";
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

export const getAllRaces = (search, speciesId) => repository.getAllRaces(search, speciesId);
export const getRaceById = (id) => repository.getRaceById(id);
export const createRace = (data) => withDatabaseErrors(() => repository.createRace(data));

export const updateRace = (id, data) => withDatabaseErrors(() => repository.updateRace(id, data));
export const deleteRace = (id) => withDatabaseErrors(() => repository.deleteRace(id), true);

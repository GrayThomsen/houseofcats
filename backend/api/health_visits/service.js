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
    } else if (["22001", "22003", "22007", "22008"].includes(error.code)) {
      error.statusCode = 400;
      error.message = "Invalid value for the database";
    }
    throw error;
  }
};

export const getAllHealthVisits = (search, rescueId) => repository.getAllHealthVisits(search, rescueId);
export const getHealthVisitById = (id) => repository.getHealthVisitById(id);
export const createHealthVisit = (data) => withDatabaseErrors(() => repository.createHealthVisit(data));
export const updateHealthVisit = (id, data) => withDatabaseErrors(() => repository.updateHealthVisit(id, data));
export const deleteHealthVisit = (id) => withDatabaseErrors(() => repository.deleteHealthVisit(id), true);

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

export const getAllStatuses = (search) => repository.getAllStatuses(search);
export const getStatusById = (id) => repository.getStatusById(id);
export const createStatus = (data) => withDatabaseErrors(() => repository.createStatus(data));
export const updateStatus = (id, data) => withDatabaseErrors(() => repository.updateStatus(id, data));
export const deleteStatus = (id) => withDatabaseErrors(() => repository.deleteStatus(id), true);

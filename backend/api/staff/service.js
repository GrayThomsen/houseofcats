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

export const getAllStaff = (filters) => repository.getAllStaff(filters);
export const getStaffById = (id) => repository.getStaffById(id);
export const getRolesByStaffId = (id) => repository.getRolesByStaffId(id);

export const createStaff = (staff) => withDatabaseErrors(() => repository.createStaff(staff));

export const updateStaff = (id, staff) => withDatabaseErrors(() => repository.updateStaff(id, staff));

export const deleteStaff = (id) => withDatabaseErrors(() => repository.deleteStaff(id), true);

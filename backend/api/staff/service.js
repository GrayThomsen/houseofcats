import * as repository from "./repository.js";

export const getAllStaff = () => repository.getAllStaff();
export const getStaffById = (id) => repository.getStaffById(id);
export const getRolesByStaffId = (id) => repository.getRolesByStaffId(id);
export const createStaff = (staff) => repository.createStaff(staff);
export const updateStaff = (id, staff) => repository.updateStaff(id, staff);
export const deleteStaff = (id) => repository.deleteStaff(id);

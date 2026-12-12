import * as repository from "./repository.js";

export const getAllStatuses = (search) => repository.getAllStatuses(search);
export const getStatusById = (id) => repository.getStatusById(id);
export const createStatus = (data) => repository.createStatus(data);
export const updateStatus = (id, data) => repository.updateStatus(id, data);
export const deleteStatus = (id) => repository.deleteStatus(id);

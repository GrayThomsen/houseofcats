import * as repository from "./repository.js";

export const getAllVaccines = (search, speciesId) => repository.getAllVaccines(search, speciesId);
export const getVaccineById = (id) => repository.getVaccineById(id);
export const createVaccine = (data) => repository.createVaccine(data);
export const updateVaccine = (id, data) => repository.updateVaccine(id, data);
export const deleteVaccine = (id) => repository.deleteVaccine(id);

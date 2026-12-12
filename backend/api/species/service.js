import * as repository from "./repository.js";

export const getAllSpecies = (search) => repository.getAllSpecies(search);
export const getSpeciesById = (id) => repository.getSpeciesById(id);
export const createSpecies = (data) => repository.createSpecies(data);
export const updateSpecies = (id, data) => repository.updateSpecies(id, data);
export const deleteSpecies = (id) => repository.deleteSpecies(id);

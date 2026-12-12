import * as repository from "./repository.js";

export const getAllRaces = (search) => repository.getAllRaces(search);
export const getRaceById = (id) => repository.getRaceById(id);
export const createRace = (data) => repository.createRace(data);
export const updateRace = (id, data) => repository.updateRace(id, data);
export const deleteRace = (id) => repository.deleteRace(id);

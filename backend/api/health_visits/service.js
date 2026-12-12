import * as repository from "./repository.js";

export const getAllHealthVisits = (search, rescueId) => repository.getAllHealthVisits(search, rescueId);
export const getHealthVisitById = (id) => repository.getHealthVisitById(id);
export const createHealthVisit = (data) => repository.createHealthVisit(data);
export const updateHealthVisit = (id, data) => repository.updateHealthVisit(id, data);
export const deleteHealthVisit = (id) => repository.deleteHealthVisit(id);

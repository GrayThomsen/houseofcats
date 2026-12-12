import * as repository from "./repository.js";

export const getVaccinesForVisit = async (id) => {
  const visit = await repository.getVisitById(id);
  if (!visit) return undefined;
  return repository.getVaccinesForVisit(id);
};

export const addVaccineToVisit = (visitId, vaccineId) =>
  repository.addVaccineToVisit(visitId, vaccineId);

export const removeVaccineFromVisit = (visitId, vaccineId) =>
  repository.removeVaccineFromVisit(visitId, vaccineId);

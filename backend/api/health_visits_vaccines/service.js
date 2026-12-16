import * as repository from "./repository.js";

export const getVaccinesForVisit = async (id) => {
  const visit = await repository.getVisitById(id);
  if (!visit) return undefined;
  return repository.getVaccinesForVisit(id);
};

export const addVaccineToVisit = async (visitId, vaccineId) => {
  const matches = await repository.vaccineMatchesVisit(visitId, vaccineId);
  if (matches === false) {
    const error = new Error("Vaccine species does not match the rescue species");
    error.statusCode = 400;
    throw error;
  }

  try {
    return await repository.addVaccineToVisit(visitId, vaccineId);
  } catch (error) {
    if (error.code === "23503") {
      error.statusCode = 400;
      error.message = "Referenced record does not exist";
    } else if (error.code === "23505") {
      error.statusCode = 409;
      error.message = "Record already exists";
    } else if (error.code === "22003" || error.code === "22008") {
      error.statusCode = 400;
      error.message = "Value is outside the database range";
    }
    throw error;
  }
};

export const removeVaccineFromVisit = (visitId, vaccineId) =>
  repository.removeVaccineFromVisit(visitId, vaccineId);

import * as repository from "./repository.js";
import { validateId } from "../../utils/validateId.js";

// get all adoptions
export const getAllAdoptions = async (req, res) => {
  const all = await repository.getAllAdoptions();
  return res.status(200).json(all);
};

//get adoption by id
export const getAdoptionById = async (req, res) => {
  const id = validateId(req.params.id);
  const adoption = await repository.getAdoptionById(id);
  // errorhandling
  if (adoption.length === 0) {
    const error = new Error("Adoption not found.");
    error.statusCode = 404;
    throw error;
  }

  return res.status(200).json(adoption);
};

export const getAdoptionHistory = async (req, res) => {
  const id = validateId(req.params.id);
  const adoptionHistory = await repository.getAdoptionHistory(id);
  // error handling
  return res.status(200).json(adoptionHistory);
};

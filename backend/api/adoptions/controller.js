import * as service from "./service.js";
import { validateId } from "../../utils/validateId.js";
import createAdoptionSchema from "../../dto/adoption_schemas/createAdoption.dto.js";
import updateAdoptionSchema from "../../dto/adoption_schemas/updateAdoption.dto.js";

// get all adoptions
export const getAllAdoptions = async (req, res) => {
  const all = await service.getAllAdoptions();
  return res.status(200).json(all);
};

//get adoption by id
export const getAdoptionById = async (req, res) => {
  const id = validateId(req.params.id);
  const adoption = await service.getAdoptionById(id);
  // errorhandling
  if (adoption.length === 0) {
    const error = new Error("Adoption not found.");
    error.statusCode = 404;
    throw error;
  }

  return res.status(200).json(adoption);
};

export const getAdoptionHistory = async (req, res) => {
  const id = validateId(req.params.rescue_id);
  const adoptionHistory = await service.getAdoptionHistory(id);
  //! error handling

  return res.status(200).json(adoptionHistory);
};

// create new adoption
export const createAdoption = async (req, res) => {
  const result = createAdoptionSchema.safeParse(req.body);

  if (!result.success) {
    const error = new Error(result.error.message);
    error.statusCode = 400;
    throw error;
  }

  const createdResult = await service.createAdoption(result.data);
  return res.status(201).json(createdResult);
};

export const deleteAdoption = async (req, res) => {
  const id = validateId(req.params.id);
  const deletedAdoption = await service.deleteAdoption(id);
  // errorhandling

  if (deletedAdoption.length === 0) {
    const error = new Error("Adoption not found.");
    error.statusCode = 404;
    throw error;
  }

  return res.status(200).json(deletedAdoption);
};

export const updateAdoption = async (req, res) => {
  const id = validateId(req.params.id);
  const result = updateAdoptionSchema.safeParse(req.body);

  if (!result.success) {
    const error = new Error(result.error.message);
    error.statusCode = 400;
    throw error;
  }

  const updatedAdoption = await service.updateAdoption({ ...result.data, id });
  if (!updatedAdoption) {
    const error = new Error("Adoption not found.");
    error.statusCode = 404;
    throw error;
  }

  return res.status(200).json(updatedAdoption);
};

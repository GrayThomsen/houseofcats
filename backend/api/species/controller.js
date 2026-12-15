import * as service from "./service.js";
import schema from "../../dto/species_schemas/createSpecies.dto.js";

const parseBody = (body) => {
  const result = schema.safeParse(body);
  if (!result.success) {
    const error = new Error(result.error.message);
    error.statusCode = 400;
    throw error;
  }
  return result.data;
};

const requireSpecies = (species) => {
  if (!species) {
    const error = new Error("Record not found");
    error.statusCode = 404;
    throw error;
  }
  return species;
};

export const getAllSpecies = async (req, res) => {
  const {search} = req.query;
  if (search !== undefined && typeof search !== "string") {
    const error = new Error("Search must be a string");
    error.statusCode = 400;
    throw error;
  }
  res.json(await service.getAllSpecies(search));
};

export const getSpeciesById = async (req, res) => {
  res.json(requireSpecies(await service.getSpeciesById(req.params.id)));
};

export const createSpecies = async (req, res) => {
  res.status(201).json(await service.createSpecies(parseBody(req.body)));
};

export const updateSpecies = async (req, res) => {
  res.json(requireSpecies(await service.updateSpecies(req.params.id, parseBody(req.body))));
};

export const deleteSpecies = async (req, res) => {
  requireSpecies(await service.deleteSpecies(req.params.id));
  res.status(204).end();
};

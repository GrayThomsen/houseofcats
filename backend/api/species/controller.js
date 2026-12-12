import * as service from "./service.js";
import schema from "../../dto/species_schemas/createSpecies.dto.js";

const getId = (id) => {
  if (typeof id !== "string" || !/^[1-9]\d*$/.test(id)) {
    const error = new Error("ID must be a positive integer");
    error.statusCode = 400;
    throw error;
  }
  return id;
};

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
  res.json(requireSpecies(await service.getSpeciesById(getId(req.params.id))));
};

export const createSpecies = async (req, res) => {
  res.status(201).json(await service.createSpecies(parseBody(req.body)));
};

export const updateSpecies = async (req, res) => {
  const id = getId(req.params.id);
  res.json(requireSpecies(await service.updateSpecies(id, parseBody(req.body))));
};

export const deleteSpecies = async (req, res) => {
  requireSpecies(await service.deleteSpecies(getId(req.params.id)));
  res.status(204).end();
};

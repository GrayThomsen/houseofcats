import * as service from "./service.js";
import schema from "../../dto/race_schemas/createRace.dto.js";

const parseBody = (body) => {
  const result = schema.safeParse(body);
  if (!result.success) {
    const error = new Error(result.error.message);
    error.statusCode = 400;
    throw error;
  }
  return result.data;
};

const requireRace = (race) => {
  if (!race) {
    const error = new Error("Record not found");
    error.statusCode = 404;
    throw error;
  }
  return race;
};

export const getAllRaces = async (req, res) => {
  const {search, species_id} = req.query;
  if (search !== undefined && typeof search !== "string") {
    const error = new Error("Search must be a string");
    error.statusCode = 400;
    throw error;
  }
  if (species_id !== undefined && (!/^\d+$/.test(species_id) || Number(species_id) < 1)) {
    const error = new Error("species_id must be a positive integer");
    error.statusCode = 400;
    throw error;
  }
  res.json(await service.getAllRaces(search, species_id === undefined ? undefined : Number(species_id)));
};

export const getRaceById = async (req, res) => {
  res.json(requireRace(await service.getRaceById(req.params.id)));
};

export const createRace = async (req, res) => {
  res.status(201).json(await service.createRace(parseBody(req.body)));
};

export const updateRace = async (req, res) => {
  res.json(requireRace(await service.updateRace(req.params.id, parseBody(req.body))));
};

export const deleteRace = async (req, res) => {
  requireRace(await service.deleteRace(req.params.id));
  res.status(204).end();
};

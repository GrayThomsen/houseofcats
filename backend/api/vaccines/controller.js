import * as service from "./service.js";
import schema from "../../dto/vaccine_schemas/createVaccine.dto.js";

const parseBody = (body) => {
  const result = schema.safeParse(body);
  if (!result.success) {
    const error = new Error(result.error.message);
    error.statusCode = 400;
    throw error;
  }
  return result.data;
};

const requireVaccine = (vaccine) => {
  if (!vaccine) {
    const error = new Error("Record not found");
    error.statusCode = 404;
    throw error;
  }
  return vaccine;
};

export const getAllVaccines = async (req, res) => {
  const {search} = req.query;
  if (search !== undefined && typeof search !== "string") {
    const error = new Error("Search must be a string");
    error.statusCode = 400;
    throw error;
  }
  res.json(await service.getAllVaccines(search));
};

export const getVaccineById = async (req, res) => {
  res.json(requireVaccine(await service.getVaccineById(req.params.id)));
};

export const createVaccine = async (req, res) => {
  res.status(201).json(await service.createVaccine(parseBody(req.body)));
};

export const updateVaccine = async (req, res) => {
  res.json(requireVaccine(await service.updateVaccine(req.params.id, parseBody(req.body))));
};

export const deleteVaccine = async (req, res) => {
  requireVaccine(await service.deleteVaccine(req.params.id));
  res.status(204).end();
};

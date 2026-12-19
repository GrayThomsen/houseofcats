import * as service from "./service.js";
import schema from "../../dto/health_visit_schemas/createHealthVisit.dto.js";

const parseBody = (body) => {
  const result = schema.safeParse(body);
  if (!result.success) {
    const error = new Error(result.error.message);
    error.statusCode = 400;
    throw error;
  }
  return result.data;
};

const requireHealthVisit = (visit) => {
  if (!visit) {
    const error = new Error("Record not found");
    error.statusCode = 404;
    throw error;
  }
  return visit;
};

export const getAllHealthVisits = async (req, res) => {
  const {search, rescue_id} = req.query;
  if (search !== undefined && typeof search !== "string") {
    const error = new Error("Search must be a string");
    error.statusCode = 400;
    throw error;
  }
  res.json(await service.getAllHealthVisits(search, rescue_id));
};

export const getHealthVisitById = async (req, res) => {
  res.json(requireHealthVisit(await service.getHealthVisitById(req.params.id)));
};

export const createHealthVisit = async (req, res) => {
  res.status(201).json(await service.createHealthVisit(parseBody(req.body)));
};

export const updateHealthVisit = async (req, res) => {
  res.json(requireHealthVisit(await service.updateHealthVisit(req.params.id, parseBody(req.body))));
};

export const deleteHealthVisit = async (req, res) => {
  requireHealthVisit(await service.deleteHealthVisit(req.params.id));
  res.status(204).end();
};

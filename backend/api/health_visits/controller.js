import * as service from "./service.js";
import schema from "../../dto/health_visit_schemas/createHealthVisit.dto.js";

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
  const rescueId = rescue_id === undefined ? undefined : getId(rescue_id);
  res.json(await service.getAllHealthVisits(search, rescueId));
};

export const getHealthVisitById = async (req, res) => {
  res.json(requireHealthVisit(await service.getHealthVisitById(getId(req.params.id))));
};

export const createHealthVisit = async (req, res) => {
  res.status(201).json(await service.createHealthVisit(parseBody(req.body)));
};

export const updateHealthVisit = async (req, res) => {
  const id = getId(req.params.id);
  res.json(requireHealthVisit(await service.updateHealthVisit(id, parseBody(req.body))));
};

export const deleteHealthVisit = async (req, res) => {
  requireHealthVisit(await service.deleteHealthVisit(getId(req.params.id)));
  res.status(204).end();
};

import * as service from "./service.js";
import schema from "../../dto/status_schemas/createStatus.dto.js";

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

const requireStatus = (status) => {
  if (!status) {
    const error = new Error("Record not found");
    error.statusCode = 404;
    throw error;
  }
  return status;
};

export const getAllStatuses = async (req, res) => {
  const {search} = req.query;
  if (search !== undefined && typeof search !== "string") {
    const error = new Error("Search must be a string");
    error.statusCode = 400;
    throw error;
  }
  res.json(await service.getAllStatuses(search));
};

export const getStatusById = async (req, res) => {
  res.json(requireStatus(await service.getStatusById(getId(req.params.id))));
};

export const createStatus = async (req, res) => {
  res.status(201).json(await service.createStatus(parseBody(req.body)));
};

export const updateStatus = async (req, res) => {
  const id = getId(req.params.id);
  res.json(requireStatus(await service.updateStatus(id, parseBody(req.body))));
};

export const deleteStatus = async (req, res) => {
  requireStatus(await service.deleteStatus(getId(req.params.id)));
  res.status(204).end();
};

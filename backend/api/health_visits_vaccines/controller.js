import * as service from "./service.js";
import schema from "../../dto/health_visit_vaccine_schemas/createHealthVisitVaccine.dto.js";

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

const requireRecord = (record) => {
  if (!record) {
    const error = new Error("Record not found");
    error.statusCode = 404;
    throw error;
  }
  return record;
};

export const getVaccinesForVisit = async (req, res) => {
  res.json(requireRecord(await service.getVaccinesForVisit(getId(req.params.id))));
};

export const addVaccineToVisit = async (req, res) => {
  const id = getId(req.params.id);
  const data = parseBody(req.body);
  res.status(201).json(await service.addVaccineToVisit(id, data.fk_vaccine_id));
};

export const removeVaccineFromVisit = async (req, res) => {
  const visitId = getId(req.params.id);
  const vaccineId = getId(req.params.vaccineId);
  requireRecord(await service.removeVaccineFromVisit(visitId, vaccineId));
  res.status(204).end();
};

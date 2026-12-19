import * as service from "./service.js";
import schema from "../../dto/health_visit_vaccine_schemas/createHealthVisitVaccine.dto.js";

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
  res.json(requireRecord(await service.getVaccinesForVisit(req.params.id)));
};

export const addVaccineToVisit = async (req, res) => {
  const data = parseBody(req.body);
  res.status(201).json(await service.addVaccineToVisit(req.params.id, data.fk_vaccine_id));
};

export const removeVaccineFromVisit = async (req, res) => {
  requireRecord(await service.removeVaccineFromVisit(req.params.id, req.params.vaccineId));
  res.status(204).end();
};

import * as rescuesServices from "./service.js";
import createRescueSchema from "../../dto/rescue_schemas/createRescue.dto.js";

const getId = (id) => {
  if (!/^[1-9]\d*$/.test(id) || Number(id) > 2147483647) {
    const error = new Error("Rescue ID must be a positive integer");
    error.statusCode = 400;
    throw error;
  }
  return Number(id);
};

const requireRescue = (rescue) => {
  if (!rescue) {
    const error = new Error("Rescue not found");
    error.statusCode = 404;
    throw error;
  }
  return rescue;
};

const parseRescue = async (body) => {
  try {
    return await createRescueSchema.parseAsync(body);
  } catch (error) {
    error.statusCode = 400;
    throw error;
  }
};

export const getAllRescues = async (req, res) => {
  const {search} = req.query;
  if (search !== undefined && typeof search !== "string") {
    const error = new Error("Search must be a string");
    error.statusCode = 400;
    throw error;
  }

  const allRescues = await rescuesServices.getAllRescues(search);
  res.status(200).json(allRescues);
};

export const getRescueById = async (req, res) => {
  const rescue = requireRescue(await rescuesServices.getRescueById(getId(req.params.id)));
  res.status(200).json(rescue);
};

export const createRescue = async (req, res) => {
  const rescueData = await parseRescue(req.body);
  const newRescue = await rescuesServices.createRescue(rescueData);
  res.status(201).json(newRescue);
};

export const updateRescue = async (req, res) => {
  const id = getId(req.params.id);
  const rescueData = await parseRescue(req.body);
  const rescue = requireRescue(await rescuesServices.updateRescue(id, rescueData));
  res.status(200).json(rescue);
};

export const deleteRescue = async (req, res) => {
  requireRescue(await rescuesServices.deleteRescue(getId(req.params.id)));
  res.status(204).end();
};

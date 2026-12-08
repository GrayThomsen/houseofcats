import * as rescuesServices from "./service.js";
import createRescueSchema from "../../dto/rescue_schemas/createRescue.dto.js";

//* Controller functions for checks and ballances with the data that is trying to reach the database.
export const getAllRescues = async (req, res) => {
  const allRescues = await rescuesServices.getAllRescues();

  if (allRescues.length === 0) {
    const error = new Error("No rescues found");
    error.statusCode = 404;
    throw error;
  }

  res.status(200).json(allRescues);
};

export const getRescueById = async (req, res) => {
  const {id} = req.params;
  const rescue = await rescuesServices.getRescueById(id);

  if (!rescue) {
    const error = new Error("Rescue not found");
    error.statusCode = 404;
    throw error;
  }

  res.status(200).json(rescue);
};

export const createRescue = async (req, res) => {
  const {body} = req;
  let rescueData;

  try {
    rescueData = await createRescueSchema.parseAsync(body);
  } catch (error) {
    error.statusCode = 400;
    throw error;
  }

  const newRescue = await rescuesServices.createRescue(rescueData);
  res.status(201).json(newRescue);
};

import * as rescuesServices from "./service.js";
import createRescueSchema from "../../dto/rescue_schemas/createRescue.dto.js";
import createRescueDogSchema from "../../dto/rescue_schemas/createRescueDog.dto.js";
import createRescueCatSchema from "../../dto/rescue_schemas/createRescueCat.dto.js";
import createRescueRodentSchema from "../../dto/rescue_schemas/createRescueRodent.dto.js";
import createRescueFishSchema from "../../dto/rescue_schemas/createRescueFish.dto.js";
import createRescueBidSchema from "../../dto/rescue_schemas/createRescueBird.dto.js";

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
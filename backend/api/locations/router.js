import express from "express";
import * as locationsController from "./controller.js";

const router = express.Router();

// GET all locations
router.get("/", locationsController.getAllLocations);

// GET specific location
router.get("/:id", locationsController.getLocationById);

// GET location staff
router.get("/:id/staff", locationsController.getLocationStaff);

// GET location rescues
router.get("/:id/rescues", locationsController.getLocationRescues);

export default router;

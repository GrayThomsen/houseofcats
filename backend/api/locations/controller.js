import * as service from "./service.js";

const requireLocation = (location) => {
  if (!location) {
    const error = new Error("Location not found");
    error.statusCode = 404;
    throw error;
  }

  return location;
};

// GET all locations
export const getAllLocations = async (req, res) => {
  res.json(await service.getAllLocations());
};

// GET specific location
export const getLocationById = async (req, res) => {
  res.json(requireLocation(await service.getLocationById(req.params.id)));
};

// GET location staff
export const getLocationStaff = async (req, res) => {
  requireLocation(await service.getLocationById(req.params.id));
  res.json(await service.getStaffByLocationId(req.params.id));
};

// GET location rescues
export const getLocationRescues = async (req, res) => {
  requireLocation(await service.getLocationById(req.params.id));
  res.json(await service.getRescuesByLocationId(req.params.id));
};

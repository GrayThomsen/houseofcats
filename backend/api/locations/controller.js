import * as repository from "./repository.js";

// GET all locations
export const getLocations = async (req, res) => {
  const locations = await repository.getAllLocations();
  console.log("locations:", locations);
  return res.status(200).json(locations);
};

// GET specific location
export const getLocationById = async (req, res) => {
  const id = req.params.id;
  const location = await repository.getLocationById(req.params.id);

  if (location) {
    return res.status(200).json(location);
  }
  throw new HTTPError(404, "Location not found.");
};

// GET location staff
export const getLocationStaff = async (req, res) => {
  const staff = await repository.getStaffByLocationId(req.params.id);
  return res.status(200).json(staff);
};

// GET location rescues
export const getLocationRescues = async (req, res) => {
  const rescues = await repository.getRescuesByLocationId(req.params.id);
  return res.status(200).json(rescues);
};

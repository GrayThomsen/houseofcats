// Service skal have en masse if else regler

// Det mest besværlige sted, alle andre steder flytter man bare rundt på tingene, men her skal man have styr på alle reglerne.

// throw og return betyder det stopper der, så sker der ikke mere

// Ting vi skal tjekke før vi kalder repositoriet: ...

import * as repository from "./repository.js";

export const getAllLocations = () => repository.getAllLocations();
export const getLocationById = (id) => repository.getLocationById(id);
export const getStaffByLocationId = (id) => repository.getStaffByLocationId(id);
export const getRescuesByLocationId = (id) => repository.getRescuesByLocationId(id);

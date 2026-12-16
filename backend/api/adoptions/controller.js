import * as repository from "./repository.js";

// get all adoptions
export const getAllAdoptions = async (req, res) => {
  const all = await repository.getAllAdoptions();
  return res.status(200).json(all);
};

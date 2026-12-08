import * as rescuesRepository from "./repository.js";

export const getAllRescues = async () => {
  return rescuesRepository.getAllRescues();
};
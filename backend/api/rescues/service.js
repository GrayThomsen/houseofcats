import * as rescuesRepository from "./repository.js";

export const getAllRescues = async () => {
  return rescuesRepository.getAllRescues();
};

export const getRescueById = async (id) => {
  return rescuesRepository.getRescueById(id);
};

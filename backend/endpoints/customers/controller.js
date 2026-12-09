import * as repository from "./repository.js";
import * as errorHandler from "../../errors/errorhandler.js";

export async function getAllCustomers(req, res) {
  const all = await repository.getAllCustomers();
  return res.status(200).json(all);
}

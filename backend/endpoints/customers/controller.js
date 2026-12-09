import * as repository from "./repository.js";

// get all customers
export const getAllCustomers = async (req, res) => {
  const all = await repository.getAllCustomers();
  return res.status(200).json(all);
};

// get customer by id
export const getCustomerById = async (req, res) => {
  const id = req.params.id;
  const single = await repository.getCustomerById(id);

  // if there is no customer with chosen ID:
  if (single.rowCount === 0) {
    // ! im not compleatly sure how the errorhandler is working 
    // ! this is not working and just to illustrate what i want it to do.
    throw new httperror(404, "Customer not found");
  }
  return res.status(200).json(single.rows[0]);
};

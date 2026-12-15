// helper function to make sure the id is a positive integer
export const validateId = (rawId) => {
  const id = Number(rawId);
  if (!Number.isInteger(id) || id < 1) {
    const error = new Error("ID must be a positive integer.");
    error.statusCode = 400;
    throw error;
  }
  return id;
};

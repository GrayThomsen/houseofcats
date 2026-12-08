// Status codes are imported, as to ensure a full rounded langauge around every http status
import {STATUS_CODES} from "node:http";

export default (err, req, res, next) => {
  const status = err.statusCode || err.status || 500;
  res.status(status).json({
    error: STATUS_CODES[status] || "The server is currently at another table",
    message:
      err.message ||
      "You have encountered a problem. We have sacrificed a Fullstack engineer, and presume it will resolve itself shortly.",
    status,
  });
};

//* How it would have looked, if not for the use of variable status code that we have imported.
// export default (err, req, res, next) => {
//   let error = "";
//   if (err.statusCode === 404) {
//     error = "Not Found";
//   } else if (err.statusCode === 400) {
//     error = "Bad Request";
//   } else if (err.statusCode === 401) {
//     error = "Unauthorized";
//   } else if (err.statusCode === 403) {
//     error = "Forbidden";
//   } else if (err.statusCode === 409) {
//     error = "Conflict";
//   } else if (err.statusCode === 418) {
//     error = "I'm a teapot";
//   } else if (err.statusCode === 500) {
//     error = "Internal Server Error";
//   }

//   res.status(err.statusCode || err.status || 500).json({
//     error: error,
//     message: err.message || "Something has gone severely wrong!",
//     status: err.statusCode || err.status || 500,
//   });
// };

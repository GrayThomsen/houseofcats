import express from "express";

import { router as customerRouter } from "./api/customers/router.js";

import rescuesRouter from "./api/rescues/router.js";
import errorHandler from "./errors/errorhandler.js";

const app = express();

app.use(express.json());

app.get("/", (req, res) => {
  res.send("Hello World");
});

app.use("/customers/", customerRouter);

app.use(rescuesRouter);
app.use(errorHandler);

app.listen(3000, () => {
  console.log("Server is running on http://localhost:3000");
});

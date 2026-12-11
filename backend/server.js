import express from "express";
import rescuesRouter from "./api/rescues/router.js";
import referenceDataRouter from "./api/reference_data/router.js";
import healthVisitsRouter from "./api/health_visits/router.js";
import errorHandler from "./errors/errorhandler.js";

const app = express();

app.use(express.json());

app.get("/", (req, res) => {
  res.send("Hello World");
});

app.use(rescuesRouter);
app.use(referenceDataRouter);
app.use(healthVisitsRouter);
app.use(errorHandler);

app.listen(3000, () => {
  console.log("Server is running on http://localhost:3000");
});

import express from "express";
import rescuesRouter from "./api/rescues/router.js";
import speciesRouter from "./api/species/router.js";
import racesRouter from "./api/races/router.js";
import vaccinesRouter from "./api/vaccines/router.js";
import statusesRouter from "./api/statuses/router.js";
import healthVisitsRouter from "./api/health_visits/router.js";
import healthVisitsVaccinesRouter from "./api/health_visits_vaccines/router.js";
import errorHandler from "./errors/errorhandler.js";

const app = express();

app.use(express.json());

app.get("/", (req, res) => {
  res.send("Hello World");
});

app.use(rescuesRouter);
app.use(speciesRouter);
app.use(racesRouter);
app.use(vaccinesRouter);
app.use(statusesRouter);
app.use(healthVisitsRouter);
app.use(healthVisitsVaccinesRouter);
app.use(errorHandler);

app.listen(3000, () => {
  console.log("Server is running on http://localhost:3000");
});

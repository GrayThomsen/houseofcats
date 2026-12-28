import express from "express";

import cors from "cors";

// import errorhandler to handle errors in the application
import errorHandler from "./errors/errorhandler.js";
// imports for routers
import rescuesRouter from "./api/rescues/router.js";
import speciesRouter from "./api/species/router.js";
import racesRouter from "./api/races/router.js";
import vaccinesRouter from "./api/vaccines/router.js";
import statusesRouter from "./api/statuses/router.js";
import healthVisitsRouter from "./api/health_visits/router.js";
import healthVisitsVaccinesRouter from "./api/health_visits_vaccines/router.js";
import customerRouter from "./api/customers/router.js";
import locationsRouter from "./api/locations/router.js";
import staffRouter from "./api/staff/router.js";
import blacklistRouter from "./api/customers/blacklist/router.js";
import adoptionsRouter from "./api/adoptions/router.js";

const app = express();
app.use(cors({ origin: "http://localhost:5173" }));

app.use(express.json());

app.get("/", (req, res) => {
  res.send("Hello World");
});

app.use("/customers/blacklist", blacklistRouter);

app.use("/customers/", customerRouter);

// locationsRouter for all GET-routes related to locations
app.use("/locations", locationsRouter);

// staffRouter for all GET-routes related to staff
app.use("/staff", staffRouter);

app.use("/adoptions", adoptionsRouter);

app.use("/rescues", rescuesRouter);
app.use("/species", speciesRouter);
app.use("/races", racesRouter);
app.use("/vaccines", vaccinesRouter);
app.use("/statuses", statusesRouter);
app.use("/health_visits", healthVisitsRouter);
app.use("/health_visits_vaccines", healthVisitsVaccinesRouter);
app.use(errorHandler);

app.listen(3000, () => {
  console.log("Server is running on http://localhost:3000");
});

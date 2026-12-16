import express from "express";
import errorHandler from "./errors/errorhandler.js";
// imports for routers
import customerRouter from "./api/customers/router.js";
import locationsRouter from "./api/locations/router.js";
import staffRouter from "./api/staff/router.js";
import rescuesRouter from "./api/rescues/router.js";
import blacklistRouter from "./api/customers/blacklist/router.js";
import adoptionsRouter from "./api/adoptions/router.js";

const app = express();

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

app.use(rescuesRouter);
app.use(errorHandler);

app.listen(3000, () => {
  console.log("Server is running on http://localhost:3000");
});

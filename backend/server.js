import express from "express";

import locationsRouter from "./mcp/locations/router.js";
import staffRouter from "./mcp/staff/router.js";

const app = express();

// locationsRouter for all GET-routes related to locations
app.use("/locations", locationsRouter);

app.use(express.json());

// staffRouter for all GET-routes related to staff
app.use("/staff", staffRouter);

app.get("/", (req, res) => {
  res.send("Hello World");
});

app.listen(3000, () => {
  console.log("Server is running on http://localhost:3000");
});

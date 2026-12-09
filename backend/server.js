import express from "express";
import { router as customerRouter } from "./endpoints/customers/router.js";

const app = express();

app.get("/", (req, res) => {
  res.send("Hello World");
});

app.listen(3000, () => {
  console.log("Server is running on http://localhost:3000");
});

app.use("/customers/", customerRouter);

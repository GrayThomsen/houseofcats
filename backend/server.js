import express from "express";
import { router as customerRouter } from "./endpoints/customers/router.js";

const app = express();

app.use(express.json());

app.get("/", (req, res) => {
  res.send("Hello World");
});

app.use("/customers/", customerRouter);

app.listen(3000, () => {
  console.log("Server is running on http://localhost:3000");
});

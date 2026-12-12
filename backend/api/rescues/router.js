import express from "express";
import {getAllRescues} from "./controller.js";

const router = express.Router();

//TODO: Just made to not get errors, while not having finished api-journeys
const notImplemented = (req, res) => {
  res.status(501).json({error: "Rescue endpoint not implemented"});
};
// Structured in order of CRUD
router.post("/rescues", notImplemented);
router.get("/rescues", getAllRescues);
router.put("/rescues/:id", notImplemented);
router.delete("/rescues/:id", notImplemented);

export default router;

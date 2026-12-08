import express from "express";
import {createRescue, getAllRescues, getRescueById} from "./controller.js";

const router = express.Router();

//TODO: Just made to not get errors, while not having finished api-journeys
const notImplemented = (req, res) => {
  res.status(501).json({error: "Rescue endpoint not implemented"});
};
//* Structured in order of CRUD
// Create
router.post("/rescues", createRescue);

// Read
router.get("/rescues", getAllRescues);
router.get("/rescues/:id", getRescueById);

// Update
router.put("/rescues/:id", notImplemented);

// Delete
router.delete("/rescues/:id", notImplemented);

export default router;

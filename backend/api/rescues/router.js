import express from "express";
import {
  createRescue,
  deleteRescue,
  getAllRescues,
  getRescueById,
  updateRescue,
} from "./controller.js";

const router = express.Router();

//* Structured in order of CRUD
// Create
router.post("/rescues", createRescue);

// Read
router.get("/rescues", getAllRescues);
router.get("/rescues/:id", getRescueById);

// Update
router.put("/rescues/:id", updateRescue);

// Delete
router.delete("/rescues/:id", deleteRescue);

export default router;

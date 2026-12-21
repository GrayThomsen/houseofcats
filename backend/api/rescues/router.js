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
router.post("/", createRescue);
  
// Read
router.get("/", getAllRescues);
router.get("/:id", getRescueById);

// Update
router.put("/:id", updateRescue);

// Delete
router.delete("/:id", deleteRescue);

export default router;

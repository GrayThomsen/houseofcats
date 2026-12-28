import express from "express";
import * as staffController from "./controller.js";

const router = express.Router();

// GET all staff
router.get("/", staffController.getAllStaff);

// GET specific staff
router.get("/:id", staffController.getStaffById);

// GET staff roles
router.get("/:id/roles", staffController.getStaffRoles);

// POST new staff
router.post("/", staffController.createStaff);

// PUT update staff
router.put("/:id", staffController.updateStaff);

// DELETE staff
router.delete("/:id", staffController.deleteStaff);

export default router;

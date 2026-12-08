import express from "express";
import * as rescuesController from ".controller.js";

const router = express.Router();

// Ordered by CRUD areas

router.post("/rescues", rescuesController.createRescue);
router.get("/rescues", rescuesController.getAllRescues);
router.put("/rescues", rescuesController.updateRescue);
router.delete("/rescues", rescuesController.deleteRescue);

export default router;

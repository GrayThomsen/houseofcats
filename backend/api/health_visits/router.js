import express from "express";
import * as controller from "./controller.js";

const router = express.Router();

router.post("/", controller.createHealthVisit);
router.get("/", controller.getAllHealthVisits);
router.get("/:id", controller.getHealthVisitById);
router.put("/:id", controller.updateHealthVisit);
router.delete("/:id", controller.deleteHealthVisit);

export default router;

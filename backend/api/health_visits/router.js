import express from "express";
import * as controller from "./controller.js";

const router = express.Router();

router.post("/health-visits", controller.createHealthVisit);
router.get("/health-visits", controller.getAllHealthVisits);
router.get("/health-visits/:id", controller.getHealthVisitById);
router.put("/health-visits/:id", controller.updateHealthVisit);
router.delete("/health-visits/:id", controller.deleteHealthVisit);

export default router;

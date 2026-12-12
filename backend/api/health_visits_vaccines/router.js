import express from "express";
import * as controller from "./controller.js";

const router = express.Router();

router.get("/health-visits/:id/vaccines", controller.getVaccinesForVisit);
router.post("/health-visits/:id/vaccines", controller.addVaccineToVisit);
router.delete("/health-visits/:id/vaccines/:vaccineId", controller.removeVaccineFromVisit);

export default router;

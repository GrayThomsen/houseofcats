import express from "express";
import * as controller from "./controller.js";

const router = express.Router();

router.get("/:id/vaccines", controller.getVaccinesForVisit);
router.post("/:id/vaccines", controller.addVaccineToVisit);
router.delete("/:id/vaccines/:vaccineId", controller.removeVaccineFromVisit);

export default router;

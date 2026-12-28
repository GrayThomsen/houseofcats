import express from "express";
import * as controller from "./controller.js";

const router = express.Router();

router.post("/", controller.createVaccine);
router.get("/", controller.getAllVaccines);
router.get("/:id", controller.getVaccineById);
router.put("/:id", controller.updateVaccine);
router.delete("/:id", controller.deleteVaccine);

export default router;

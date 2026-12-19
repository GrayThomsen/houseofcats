import express from "express";
import * as controller from "./controller.js";

const router = express.Router();

router.post("/species", controller.createSpecies);
router.get("/species", controller.getAllSpecies);
router.get("/species/:id", controller.getSpeciesById);
router.put("/species/:id", controller.updateSpecies);
router.delete("/species/:id", controller.deleteSpecies);

export default router;

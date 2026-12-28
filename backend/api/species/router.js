import express from "express";
import * as controller from "./controller.js";

const router = express.Router();

router.post("/", controller.createSpecies);
router.get("/", controller.getAllSpecies);
router.get("/:id", controller.getSpeciesById);
router.put("/:id", controller.updateSpecies);
router.delete("/:id", controller.deleteSpecies);

export default router;

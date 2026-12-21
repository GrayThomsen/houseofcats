import express from "express";
import * as controller from "./controller.js";

const router = express.Router();

router.post("/", controller.createRace);
router.get("/", controller.getAllRaces);
router.get("/:id", controller.getRaceById);
router.put("/:id", controller.updateRace);
router.delete("/:id", controller.deleteRace);

export default router;

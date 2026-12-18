import express from "express";
import * as controller from "./controller.js";

const router = express.Router();

router.post("/races", controller.createRace);
router.get("/races", controller.getAllRaces);
router.get("/races/:id", controller.getRaceById);
router.put("/races/:id", controller.updateRace);
router.delete("/races/:id", controller.deleteRace);

export default router;

import express from "express";
import * as controller from "./controller.js";

const router = express.Router();

router.post("/vaccines", controller.createVaccine);
router.get("/vaccines", controller.getAllVaccines);
router.get("/vaccines/:id", controller.getVaccineById);
router.put("/vaccines/:id", controller.updateVaccine);
router.delete("/vaccines/:id", controller.deleteVaccine);

export default router;

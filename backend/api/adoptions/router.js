import express from "express";
import * as controller from "./controller.js";

const router = express.Router();

router.get("/", controller.getAllAdoptions);

router.post("/", controller.createAdoption);

router.get("/:rescue_id/history", controller.getAdoptionHistory);

router.get("/:id", controller.getAdoptionById);

router.delete("/:id", controller.deleteAdoption);

router.put("/:id", controller.updateAdoption);
export default router;

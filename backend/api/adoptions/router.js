import express from "express";
import * as controller from "./controller.js";

const router = express.Router();

router.get("/", controller.getAllAdoptions);

router.get("/:rescue_id/history", controller.getAdoptionHistory);

router.get("/:id", controller.getAdoptionById);

export default router;

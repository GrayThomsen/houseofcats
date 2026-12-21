import express from "express";
import * as controller from "./controller.js";

const router = express.Router();

router.post("/", controller.createStatus);
router.get("/", controller.getAllStatuses);
router.get("/:id", controller.getStatusById);
router.put("/:id", controller.updateStatus);
router.delete("/:id", controller.deleteStatus);

export default router;

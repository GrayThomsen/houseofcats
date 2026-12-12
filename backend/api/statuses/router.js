import express from "express";
import * as controller from "./controller.js";

const router = express.Router();

router.post("/statuses", controller.createStatus);
router.get("/statuses", controller.getAllStatuses);
router.get("/statuses/:id", controller.getStatusById);
router.put("/statuses/:id", controller.updateStatus);
router.delete("/statuses/:id", controller.deleteStatus);

export default router;

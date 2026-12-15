import express from "express";
import * as controller from "./controller.js";

const router = express.Router();

router.get("/", controller.getAllBlacklistedCustomers);

router.post("/", controller.createBlacklisted);

router.get("/:id", controller.getBlacklistedCustomerById);

// ! maybe name should be deleteBlacklist instead of removeBlacklist
router.delete("/:id", controller.removeBlacklist);

export default router;

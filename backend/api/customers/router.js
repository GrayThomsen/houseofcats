import express from "express";
import * as controller from "./controller.js";

const router = express.Router();

router.get("/", controller.getAllCustomers);

router.post("/", controller.createCustomer);

// --- blacklist ---- //
router.get("/blacklist", controller.getAllBlacklistedCustomers);

router.post("/blacklist/", controller.createBlacklisted);

router.get("/blacklist/:id", controller.getBlacklistedCustomerById);

// ! maybe name should be deleteBlacklist instead of removeBlacklist
router.delete("/blacklist/:id", controller.removeBlacklist);

router.get("/:id", controller.getCustomerById);

router.delete("/:id", controller.deleteCustomer);

// router.put("/:id", controller.updateCustomer);

export default router;

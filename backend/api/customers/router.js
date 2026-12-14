import express from "express";
import * as controller from "./controller.js";

const router = express.Router();

router.get("/", controller.getAllCustomers);

router.post("/", controller.createCustomer);

router.get("/:id", controller.getCustomerById);

router.delete("/:id", controller.deleteCustomer);

// router.put("/:id", controller.updateCustomer);

// --- blacklist ----
router.get("/customers/blacklist", controller.getAllBlacklistedCustomers);

export default router;

import express from "express";
import * as controller from "./controller.js";

export const router = express.Router();
router.get("/", controller.getAllCustomers);

router.get("/:id", controller.getCustomerById);

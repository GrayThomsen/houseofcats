import express from "express";
import * as z from "zod";
import {createCrudRouter} from "../crud.js";
import createSpeciesSchema from "../../dto/species_schemas/createSpecies.dto.js";
import createRaceSchema from "../../dto/race_schemas/createRace.dto.js";
import createStatusSchema from "../../dto/status_schemas/createStatus.dto.js";

const router = express.Router();

const resources = [
  {
    path: "/species", table: "species", schema: createSpeciesSchema,
    columns: ["name"], searchFields: ["name"],
    guard: {
      field: "name",
      references: `SELECT EXISTS (SELECT 1 FROM races JOIN rescues ON rescues.fk_race_id = races.id
        WHERE races.fk_species_id = $1) AS in_use`,
    },
  },
  {
    path: "/races", table: "races", schema: createRaceSchema,
    columns: ["name", "fk_species_id"], searchFields: ["name"],
    guard: {
      field: "fk_species_id",
      references: "SELECT EXISTS (SELECT 1 FROM rescues WHERE fk_race_id = $1) AS in_use",
    },
  },
  {
    path: "/vaccines", table: "vaccines",
    schema: z.strictObject({
      title: z.string().trim().min(1).max(255).nullable(),
      made_for_fk_species: z.number().int().positive().max(2147483647),
    }),
    columns: ["title", "made_for_fk_species"], searchFields: ["title"],
  },
  {
    path: "/statuses", table: "statuses", schema: createStatusSchema,
    columns: ["title"], searchFields: ["title"],
  },
];

for (const resource of resources) router.use(createCrudRouter(resource));

export default router;

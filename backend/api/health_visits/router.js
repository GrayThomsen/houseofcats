import express from "express";
import * as z from "zod";
import {pool} from "../../db.js";
import {createCrudRouter, databaseErrors, parseBody, parseId, requireRow} from "../crud.js";

const router = express.Router();
const idSchema = z.number().int().positive().max(2147483647);
const localTimestamp = z.iso.datetime({local: true})
  .refine((value) => /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d{1,6})?$/.test(value),
    "Expected a local timestamp without a time zone");

router.get("/health-visits/:id/vaccines", async (req, res) => {
  const id = parseId(req.params.id);
  const visit = await pool.query("SELECT id FROM health_visits WHERE id = $1", [id]);
  requireRow(visit.rows[0]);
  const vaccines = await pool.query(
    `SELECT vaccines.* FROM vaccines
     JOIN health_visits_vaccines ON health_visits_vaccines.fk_vaccine_id = vaccines.id
     WHERE health_visits_vaccines.fk_health_visit_id = $1 ORDER BY vaccines.id`,
    [id],
  );
  res.json(vaccines.rows);
});

router.post("/health-visits/:id/vaccines", async (req, res) => {
  const id = parseId(req.params.id);
  const data = parseBody(z.strictObject({fk_vaccine_id: idSchema}), req.body);
  const result = await databaseErrors(() => pool.query(
    `INSERT INTO health_visits_vaccines (fk_health_visit_id, fk_vaccine_id)
     VALUES ($1, $2) RETURNING *`,
    [id, data.fk_vaccine_id],
  ));
  res.status(201).json(result.rows[0]);
});

router.delete("/health-visits/:id/vaccines/:vaccineId", async (req, res) => {
  const result = await pool.query(
    `DELETE FROM health_visits_vaccines WHERE fk_health_visit_id = $1 AND fk_vaccine_id = $2
     RETURNING fk_health_visit_id`,
    [parseId(req.params.id), parseId(req.params.vaccineId)],
  );
  requireRow(result.rows[0]);
  res.status(204).end();
});

router.use(createCrudRouter({
  path: "/health-visits",
  table: "health_visits",
  schema: z.strictObject({
    fk_rescue_id: idSchema.nullable(),
    created_date: localTimestamp,
    title: z.string().trim().min(1).max(255),
    note: z.string().nullable(),
    updated_date: localTimestamp.nullable(),
  }),
  columns: ["fk_rescue_id", "created_date", "title", "note", "updated_date"],
  searchFields: ["title", "note"],
  filter: {query: "rescue_id", column: "fk_rescue_id"},
  projection: `id, fk_rescue_id, replace(created_date::text, ' ', 'T') AS created_date,
    title, note, replace(updated_date::text, ' ', 'T') AS updated_date`,
}));

export default router;

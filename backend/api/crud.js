import express from "express";
import {pool} from "../db.js";

export const httpError = (statusCode, message) => {
  const error = new Error(message);
  error.statusCode = statusCode;
  return error;
};

export const parseId = (value) => {
  if (typeof value !== "string" || !/^[1-9]\d*$/.test(value) || Number(value) > 2147483647) {
    throw httpError(400, "ID must be a positive 32-bit integer");
  }
  return Number(value);
};

export const parseBody = (schema, body) => {
  const result = schema.safeParse(body);
  if (!result.success) throw httpError(400, result.error.message);
  return result.data;
};

export const requireRow = (row) => {
  if (!row) throw httpError(404, "Record not found");
  return row;
};

export const databaseErrors = async (operation, deleting = false) => {
  try {
    return await operation();
  } catch (error) {
    if (error.code === "23503") {
      throw httpError(deleting ? 409 : 400, deleting
        ? "Record is referenced by other records"
        : "Referenced record does not exist");
    }
    if (error.code === "23505") throw httpError(409, "Record already exists");
    if (error.code === "22003" || error.code === "22008") {
      throw httpError(400, "Value is outside the database range");
    }
    throw error;
  }
};

const updateGuarded = async (config, id, data, updateSql, values) => {
  const client = await pool.connect();
  try {
    await client.query("BEGIN");
    const current = (await client.query(
      `SELECT ${config.guard.field} FROM ${config.table} WHERE id = $1 FOR UPDATE`,
      [id],
    )).rows[0];
    if (!current) {
      await client.query("COMMIT");
      return undefined;
    }
    if (current[config.guard.field] !== data[config.guard.field]) {
      const result = await client.query(config.guard.references, [id]);
      if (result.rows[0].in_use) {
        throw httpError(409, "Classification cannot be changed while rescues use it");
      }
    }
    const result = await client.query(updateSql, values);
    await client.query("COMMIT");
    return result.rows[0];
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
};

// Table, column and SQL fragments come only from the static resource definitions.
export const createCrudRouter = (config) => {
  const router = express.Router();
  const {path, table, schema, columns, searchFields} = config;
  const projection = config.projection || "*";
  const updateSql = `UPDATE ${table} SET ${columns.map((column, i) => `${column} = $${i + 1}`).join(", ")}
    WHERE id = $${columns.length + 1} RETURNING ${projection}`;

  router.get(path, async (req, res) => {
    const {search} = req.query;
    if (search !== undefined && typeof search !== "string") {
      throw httpError(400, "Search must be a string");
    }
    const values = [];
    const conditions = [];
    if (search) {
      values.push(search);
      conditions.push(`EXISTS (SELECT 1 FROM unnest(ARRAY[${searchFields.join(", ")}]) AS field
        WHERE strpos(lower(field), lower($${values.length})) > 0)`);
    }
    if (config.filter && req.query[config.filter.query] !== undefined) {
      values.push(parseId(req.query[config.filter.query]));
      conditions.push(`${config.filter.column} = $${values.length}`);
    }
    const where = conditions.length ? `WHERE ${conditions.join(" AND ")}` : "";
    const result = await pool.query(`SELECT ${projection} FROM ${table} ${where} ORDER BY id`, values);
    res.json(result.rows);
  });

  router.get(`${path}/:id`, async (req, res) => {
    const result = await pool.query(`SELECT ${projection} FROM ${table} WHERE id = $1`, [parseId(req.params.id)]);
    res.json(requireRow(result.rows[0]));
  });

  router.post(path, async (req, res) => {
    const data = parseBody(schema, req.body);
    const result = await databaseErrors(() => pool.query(
      `INSERT INTO ${table} (${columns.join(", ")})
       VALUES (${columns.map((_, i) => `$${i + 1}`).join(", ")}) RETURNING ${projection}`,
      columns.map((column) => data[column]),
    ));
    res.status(201).json(result.rows[0]);
  });

  router.put(`${path}/:id`, async (req, res) => {
    const id = parseId(req.params.id);
    const data = parseBody(schema, req.body);
    const values = [...columns.map((column) => data[column]), id];
    const row = await databaseErrors(async () => config.guard
      ? updateGuarded(config, id, data, updateSql, values)
      : (await pool.query(updateSql, values)).rows[0]);
    res.json(requireRow(row));
  });

  router.delete(`${path}/:id`, async (req, res) => {
    const id = parseId(req.params.id);
    const result = await databaseErrors(
      () => pool.query(`DELETE FROM ${table} WHERE id = $1 RETURNING id`, [id]),
      true,
    );
    requireRow(result.rows[0]);
    res.status(204).end();
  });
  return router;
};

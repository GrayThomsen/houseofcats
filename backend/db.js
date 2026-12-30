/* Database connection setup */
import "dotenv/config";
import {Pool, types} from "pg";

/* Return DATE columns as "YYYY-MM-DD"; a JS Date would shift the day when serialized to UTC */
/* This is needed, since we are in Denmark and want to avoid timezone shifts for DATE columns */
types.setTypeParser(types.builtins.DATE, (value) => value);

/* Initialize PostgreSQL connection pool */
const pool = new Pool({
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT),
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
});

export {pool};

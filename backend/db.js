/* Database connection setup */
import "dotenv/config";
import { Pool } from "pg";

/* Initialize PostgreSQL connection pool */
const pool = new Pool({
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT),
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
});

export { pool };

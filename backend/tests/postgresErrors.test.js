import {test} from "node:test";
import assert from "node:assert/strict";
import {
  DATABASE_ERROR_TYPES,
  POSTGRES_ERROR_CODES,
  getDatabaseErrorType,
} from "../errors/postgresErrors.js";

test("classifies PostgreSQL SQLSTATE values by their documented meaning", () => {
  assert.equal(
    getDatabaseErrorType({code: POSTGRES_ERROR_CODES.FOREIGN_KEY_VIOLATION}),
    DATABASE_ERROR_TYPES.FOREIGN_KEY_VIOLATION,
  );
  assert.equal(
    getDatabaseErrorType({code: POSTGRES_ERROR_CODES.UNIQUE_VIOLATION}),
    DATABASE_ERROR_TYPES.UNIQUE_VIOLATION,
  );
  assert.equal(
    getDatabaseErrorType({code: POSTGRES_ERROR_CODES.STRING_DATA_RIGHT_TRUNCATION}),
    DATABASE_ERROR_TYPES.STRING_DATA_RIGHT_TRUNCATION,
  );
  assert.equal(
    getDatabaseErrorType({code: POSTGRES_ERROR_CODES.NUMERIC_VALUE_OUT_OF_RANGE}),
    DATABASE_ERROR_TYPES.NUMERIC_VALUE_OUT_OF_RANGE,
  );
  assert.equal(
    getDatabaseErrorType({code: POSTGRES_ERROR_CODES.INVALID_DATETIME_FORMAT}),
    DATABASE_ERROR_TYPES.INVALID_DATETIME_FORMAT,
  );
  assert.equal(
    getDatabaseErrorType({code: POSTGRES_ERROR_CODES.DATETIME_FIELD_OVERFLOW}),
    DATABASE_ERROR_TYPES.DATETIME_FIELD_OVERFLOW,
  );
  assert.equal(getDatabaseErrorType({code: "unrecognized"}), undefined);
  assert.equal(getDatabaseErrorType(new Error("not a database error")), undefined);
});

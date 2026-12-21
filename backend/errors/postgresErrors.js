// Typical postgres error codes and their corresponding database error types.
// see https://www.postgresql.org/docs/current/errcodes-appendix.html for more information on postgres error codes
// This file maps common PostgreSQL error codes to more readable database error types.

//object.freeze is used to make the error code and error type objects immutable, preventing accidental modifications
export const POSTGRES_ERROR_CODES = Object.freeze({
  FOREIGN_KEY_VIOLATION: "23503",
  UNIQUE_VIOLATION: "23505",
  STRING_DATA_RIGHT_TRUNCATION: "22001",
  NUMERIC_VALUE_OUT_OF_RANGE: "22003",
  INVALID_DATETIME_FORMAT: "22007",
  DATETIME_FIELD_OVERFLOW: "22008",
});

export const DATABASE_ERROR_TYPES = Object.freeze({
  FOREIGN_KEY_VIOLATION: "foreign-key-violation",
  UNIQUE_VIOLATION: "unique-violation",
  STRING_DATA_RIGHT_TRUNCATION: "string-data-right-truncation",
  NUMERIC_VALUE_OUT_OF_RANGE: "numeric-value-out-of-range",
  INVALID_DATETIME_FORMAT: "invalid-datetime-format",
  DATETIME_FIELD_OVERFLOW: "datetime-field-overflow",
});

const errorTypesByCode = new Map([
  [
    POSTGRES_ERROR_CODES.FOREIGN_KEY_VIOLATION,
    DATABASE_ERROR_TYPES.FOREIGN_KEY_VIOLATION,
  ],
  [
    POSTGRES_ERROR_CODES.UNIQUE_VIOLATION,
    DATABASE_ERROR_TYPES.UNIQUE_VIOLATION,
  ],
  [
    POSTGRES_ERROR_CODES.STRING_DATA_RIGHT_TRUNCATION,
    DATABASE_ERROR_TYPES.STRING_DATA_RIGHT_TRUNCATION,
  ],
  [
    POSTGRES_ERROR_CODES.NUMERIC_VALUE_OUT_OF_RANGE,
    DATABASE_ERROR_TYPES.NUMERIC_VALUE_OUT_OF_RANGE,
  ],
  [
    POSTGRES_ERROR_CODES.INVALID_DATETIME_FORMAT,
    DATABASE_ERROR_TYPES.INVALID_DATETIME_FORMAT,
  ],
  [
    POSTGRES_ERROR_CODES.DATETIME_FIELD_OVERFLOW,
    DATABASE_ERROR_TYPES.DATETIME_FIELD_OVERFLOW,
  ],
]);

export const getDatabaseErrorType = (error) =>
  typeof error?.code === "string"
    ? errorTypesByCode.get(error.code)
    : undefined;

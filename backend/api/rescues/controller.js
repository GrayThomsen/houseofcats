import * as rescuesServices from "./service.js";
import createRescueSchema from "../../dto/rescue_schemas/createRescue.dto.js";

const searchableFields = new Set([
  "name",
  "sex",
  "color",
  "notes",
  "race",
  "species",
  "location",
  "dependant",
]);

const parseSearchFields = (value) => {
  if (value === undefined) return undefined;
  if (typeof value !== "string") {
    const error = new Error("Search fields must be a comma-separated string");
    error.statusCode = 400;
    throw error;
  }

  const fields = [...new Set(value.split(",").map((field) => field.trim()))];
  if (
    fields.length === 0 ||
    fields.some((field) => !searchableFields.has(field))
  ) {
    const error = new Error("Search fields contain an unsupported field");
    error.statusCode = 400;
    throw error;
  }
  return fields;
};

const parsePositiveInteger = (name, value, defaultValue, max) => {
  if (value === undefined) return defaultValue;
  if (!/^\d+$/.test(value) || Number(value) < 1 || Number(value) > max) {
    const error = new Error(
      `${name} must be a positive integer${max ? ` no greater than ${max}` : ""}`,
    );
    error.statusCode = 400;
    throw error;
  }
  return Number(value);
};

const parseBoolean = (name, value) => {
  if (value === undefined) return false;
  if (value !== "true" && value !== "false") {
    const error = new Error(`${name} must be true or false`);
    error.statusCode = 400;
    throw error;
  }
  return value === "true";
};

const requireRescue = (rescue) => {
  if (!rescue) {
    const error = new Error("Rescue not found");
    error.statusCode = 404;
    throw error;
  }
  return rescue;
};

const parseRescue = async (body) => {
  try {
    return await createRescueSchema.parseAsync(body);
  } catch (error) {
    error.statusCode = 400;
    throw error;
  }
};

export const getAllRescues = async (req, res) => {
  const {
    search,
    search_fields,
    species_id,
    race_id,
    location_id,
    include_adopted,
    page,
    page_size,
  } = req.query;
  if (search !== undefined && typeof search !== "string") {
    const error = new Error("Search must be a string");
    error.statusCode = 400;
    throw error;
  }

  const numericFilters = {};
  for (const [name, value] of Object.entries({
    speciesId: species_id,
    raceId: race_id,
    locationId: location_id,
  })) {
    if (value !== undefined && (!/^\d+$/.test(value) || Number(value) < 1)) {
      const error = new Error(`${name} must be a positive integer`);
      error.statusCode = 400;
      throw error;
    }
    numericFilters[name] = value === undefined ? undefined : Number(value);
  }

  const pagination = {
    page: parsePositiveInteger("Page", page, 1, 2147483647),
    pageSize: parsePositiveInteger("Page size", page_size, 10, 100),
  };
  const allRescues = await rescuesServices.getAllRescues({
    search,
    searchFields: parseSearchFields(search_fields),
    ...numericFilters,
    includeAdopted: parseBoolean("Include adopted", include_adopted),
    ...pagination,
  });
  res.status(200).json(allRescues);
};

export const getRescueById = async (req, res) => {
  const rescue = requireRescue(await rescuesServices.getRescueById(req.params.id));
  res.status(200).json(rescue);
};

export const createRescue = async (req, res) => {
  const rescueData = await parseRescue(req.body);
  const newRescue = await rescuesServices.createRescue(rescueData);
  res.status(201).json(newRescue);
};

export const updateRescue = async (req, res) => {
  const rescueData = await parseRescue(req.body);
  const rescue = requireRescue(await rescuesServices.updateRescue(req.params.id, rescueData));
  res.status(200).json(rescue);
};

export const deleteRescue = async (req, res) => {
  requireRescue(await rescuesServices.deleteRescue(req.params.id));
  res.status(204).end();
};

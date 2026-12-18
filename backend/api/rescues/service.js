import * as repository from "./repository.js";
import catSchema from "../../dto/rescue_schemas/createRescueCat.dto.js";
import dogSchema from "../../dto/rescue_schemas/createRescueDog.dto.js";
import rodentSchema from "../../dto/rescue_schemas/createRescueRodent.dto.js";
import fishSchema from "../../dto/rescue_schemas/createRescueFish.dto.js";
import birdSchema from "../../dto/rescue_schemas/createRescueBird.dto.js";

const subtypes = [
  {type: "cat", names: ["cat", "kat"], schema: catSchema},
  {type: "dog", names: ["dog", "hund"], schema: dogSchema},
  {type: "rodent", names: ["rodent", "gnaver"], schema: rodentSchema},
  {type: "fish", names: ["fish", "fisk"], schema: fishSchema},
  {type: "bird", names: ["bird", "fugl"], schema: birdSchema},
];
const subtypeFields = [
  "chipped",
  "grooming",
  "outdoor",
  "activity_level",
  "living_space",
];

const getSubtype = async (data) => {
  const fields = Object.fromEntries(
    subtypeFields
      .filter((field) => Object.hasOwn(data, field))
      .map((field) => [field, data[field]]),
  );
  const species =
    data.fk_race_id === null
      ? null
      : await repository.getSpeciesByRaceId(data.fk_race_id);
  if (data.fk_race_id !== null && !species) {
    const error = new Error("Race not found");
    error.statusCode = 400;
    throw error;
  }

  const subtype = subtypes.find(({names}) =>
    names.includes(species?.toLowerCase()),
  );
  if (!subtype) {
    if (Object.keys(fields).length) {
      const error = new Error("Subtype fields require a matching species");
      error.statusCode = 400;
      throw error;
    }
    return undefined;
  }

  if (Object.keys(fields).length === 0) {
    return undefined;
  }

  const result = subtype.schema.omit({fk_rescue_id: true}).safeParse(fields);
  if (!result.success) {
    const error = new Error(result.error.message);
    error.statusCode = 400;
    throw error;
  }
  return {type: subtype.type, data: result.data};
};

export const getAllRescues = (filters) => repository.getAllRescues(filters);
export const getRescueById = (id) => repository.getRescueById(id);
export const createRescue = async (data) =>
  repository.createRescue(data, await getSubtype(data));
export const updateRescue = async (id, data) =>
  repository.updateRescue(id, data, await getSubtype(data));
export const deleteRescue = (id) => repository.deleteRescue(id);

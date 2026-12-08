import * as rescuesRepository from "./repository.js";
import createRescueBirdSchema from "../../dto/rescue_schemas/createRescueBird.dto.js";
import createRescueCatSchema from "../../dto/rescue_schemas/createRescueCat.dto.js";
import createRescueDogSchema from "../../dto/rescue_schemas/createRescueDog.dto.js";
import createRescueFishSchema from "../../dto/rescue_schemas/createRescueFish.dto.js";
import createRescueRodentSchema from "../../dto/rescue_schemas/createRescueRodent.dto.js";

const expansionTypes = new Map([
  ["cat", {
    names: ["cat", "kat"],
    schema: createRescueCatSchema.omit({fk_rescue_id: true}),
  }],
  ["dog", {
    names: ["dog", "hund"],
    schema: createRescueDogSchema.omit({fk_rescue_id: true}),
  }],
  ["rodent", {
    names: ["rodent", "gnaver"],
    schema: createRescueRodentSchema.omit({fk_rescue_id: true}),
  }],
  ["fish", {
    names: ["fish", "fisk"],
    schema: createRescueFishSchema.omit({fk_rescue_id: true}),
  }],
  ["bird", {
    names: ["bird", "fugl"],
    schema: createRescueBirdSchema.omit({fk_rescue_id: true}),
  }],
]);

const getExpansionType = (speciesName) => {
  const normalizedName = speciesName.toLocaleLowerCase();

  return [...expansionTypes.entries()].find(([, expansion]) =>
    expansion.names.includes(normalizedName),
  );
};

const expansionFields = [
  "chipped",
  "grooming",
  "outdoor",
  "activity_level",
  "living_space",
];

export const getAllRescues = async () => {
  return rescuesRepository.getAllRescues();
};

export const getRescueById = async (id) => {
  return rescuesRepository.getRescueById(id);
};

export const createRescue = async (rescueData) => {
  if (rescueData.fk_race_id === null) {
    const providedExpansionField = expansionFields.find((field) =>
      Object.hasOwn(rescueData, field),
    );

    if (providedExpansionField) {
      const error = new Error(
        `Expanded rescue field "${providedExpansionField}" requires a race`,
      );
      error.statusCode = 400;
      throw error;
    }

    return rescuesRepository.createRescue(rescueData);
  }

  const speciesName = await rescuesRepository.getSpeciesByRaceId(
    rescueData.fk_race_id,
  );

  if (!speciesName) {
    const error = new Error("Race not found");
    error.statusCode = 400;
    throw error;
  }

  const expansionEntry = getExpansionType(speciesName);

  if (!expansionEntry) {
    const providedExpansionField = expansionFields.find((field) =>
      Object.hasOwn(rescueData, field),
    );

    if (providedExpansionField) {
      const error = new Error(
        `Expanded rescue field "${providedExpansionField}" is not valid for species "${speciesName}"`,
      );
      error.statusCode = 400;
      throw error;
    }

    return rescuesRepository.createRescue(rescueData);
  }

  const [type, expansion] = expansionEntry;
  const schemaFields = Object.keys(expansion.schema.shape);
  const invalidField = expansionFields.find(
    (field) =>
      !schemaFields.includes(field) && Object.hasOwn(rescueData, field),
  );

  if (invalidField) {
    const error = new Error(
      `Expanded rescue field "${invalidField}" is not valid for species "${speciesName}"`,
    );
    error.statusCode = 400;
    throw error;
  }

  const expansionData = Object.fromEntries(
    schemaFields.map((field) => [field, rescueData[field]]),
  );

  let validatedExpansionData;
  try {
    validatedExpansionData = await expansion.schema.parseAsync(expansionData);
  } catch (error) {
    error.statusCode = 400;
    throw error;
  }

  return rescuesRepository.createRescue(rescueData, {
    type,
    data: validatedExpansionData,
  });
};
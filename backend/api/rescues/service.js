import * as rescuesRepository from "./repository.js";
import createRescueBirdSchema from "../../dto/rescue_schemas/createRescueBird.dto.js";
import createRescueCatSchema from "../../dto/rescue_schemas/createRescueCat.dto.js";
import createRescueDogSchema from "../../dto/rescue_schemas/createRescueDog.dto.js";
import createRescueFishSchema from "../../dto/rescue_schemas/createRescueFish.dto.js";
import createRescueRodentSchema from "../../dto/rescue_schemas/createRescueRodent.dto.js";

const subTypes = new Map([
  [
    "cat",
    {
      names: ["cat", "kat"],
      schema: createRescueCatSchema.omit({fk_rescue_id: true}),
    },
  ],
  [
    "dog",
    {
      names: ["dog", "hund"],
      schema: createRescueDogSchema.omit({fk_rescue_id: true}),
    },
  ],
  [
    "rodent",
    {
      names: ["rodent", "gnaver"],
      schema: createRescueRodentSchema.omit({fk_rescue_id: true}),
    },
  ],
  [
    "fish",
    {
      names: ["fish", "fisk"],
      schema: createRescueFishSchema.omit({fk_rescue_id: true}),
    },
  ],
  [
    "bird",
    {
      names: ["bird", "fugl"],
      schema: createRescueBirdSchema.omit({fk_rescue_id: true}),
    },
  ],
]);

const getExpansionType = (speciesName) => {
  const normalizedName = speciesName.toLocaleLowerCase();

  return [...subTypes.entries()].find(([, expansion]) =>
    expansion.names.includes(normalizedName),
  );
};

const subTypeFields = [
  "chipped",
  "grooming",
  "outdoor",
  "activity_level",
  "living_space",
];

export const getAllRescues = async (search) => {
  return rescuesRepository.getAllRescues(search);
};

export const getRescueById = async (id) => {
  return rescuesRepository.getRescueById(id);
};

const validateSubType = async (rescueData) => {
  if (rescueData.fk_race_id === null) {
    const providedSupTypeField = subTypeFields.find((field) =>
      Object.hasOwn(rescueData, field),
    );

    if (providedSupTypeField) {
      const error = new Error(
        `Expanded rescue field "${providedSupTypeField}" requires a race`,
      );
      error.statusCode = 400;
      throw error;
    }

    return undefined;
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
    const providedSubTypeField = subTypeFields.find((field) =>
      Object.hasOwn(rescueData, field),
    );

    if (providedSubTypeField) {
      const error = new Error(
        `Expanded rescue field "${providedSubTypeField}" is not valid for species "${speciesName}"`,
      );
      error.statusCode = 400;
      throw error;
    }

    return undefined;
  }

  const [type, subType] = expansionEntry;
  const schemaFields = Object.keys(subType.schema.shape);
  const invalidField = subTypeFields.find(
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

  const subTypeData = Object.fromEntries(
    schemaFields.map((field) => [field, rescueData[field]]),
  );

  let validatedExpansionData;
  try {
    validatedExpansionData = await subType.schema.parseAsync(subTypeData);
  } catch (error) {
    error.statusCode = 400;
    throw error;
  }

  return {type, data: validatedExpansionData};
};

export const createRescue = async (rescueData) => {
  const subType = await validateSubType(rescueData);
  return rescuesRepository.createRescue(rescueData, subType);
};

export const updateRescue = async (id, rescueData) => {
  const subType = await validateSubType(rescueData);
  return rescuesRepository.updateRescue(id, rescueData, subType);
};

export const deleteRescue = async (id) => {
  return rescuesRepository.deleteRescue(id);
};

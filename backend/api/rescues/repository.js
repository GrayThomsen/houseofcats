import {pool} from "../../db.js";

const rescueSelect = /* SQL */ `
  SELECT r.*, COALESCE(
    to_jsonb(c) - 'fk_rescue_id',
    to_jsonb(d) - 'fk_rescue_id',
    to_jsonb(rod) - 'fk_rescue_id',
    to_jsonb(f) - 'fk_rescue_id',
    to_jsonb(b) - 'fk_rescue_id',
    '{}'::jsonb
  ) AS subtype
  FROM rescues r
  LEFT JOIN rescue_cats c ON c.fk_rescue_id = r.id
  LEFT JOIN rescue_dogs d ON d.fk_rescue_id = r.id
  LEFT JOIN rescue_rodents rod ON rod.fk_rescue_id = r.id
  LEFT JOIN rescue_fish f ON f.fk_rescue_id = r.id
  LEFT JOIN rescue_birds b ON b.fk_rescue_id = r.id
  LEFT JOIN races ON races.id = r.fk_race_id
  LEFT JOIN species ON species.id = races.fk_species_id`;

const flattenRescue = ({subtype, ...rescue}) => ({...rescue, ...subtype});

export const getAllRescues = async (search) => {
  const result = await pool.query(
    `${rescueSelect}
     WHERE $1::text IS NULL OR EXISTS (
       SELECT 1 FROM unnest(ARRAY[r.name, r.sex, r.color, r.notes, races.name, species.name]) AS field
       WHERE strpos(lower(field), lower($1)) > 0
     )
     ORDER BY r.id`,
    [search === undefined || search === "" ? null : search],
  );
  return result.rows.map(flattenRescue);
};

export const getRescueById = async (id) => {
  const result = await pool.query(`${rescueSelect} WHERE r.id = $1`, [id]);
  return result.rows[0] ? flattenRescue(result.rows[0]) : undefined;
};

export const getSpeciesByRaceId = async (raceId, client) => {
  const race = await client.query(
    "SELECT fk_species_id FROM races WHERE id = $1 FOR SHARE",
    [raceId],
  );
  if (!race.rows[0]) return undefined;
  const result = await client.query(
    /* SQL */
    "SELECT name FROM species WHERE id = $1 FOR SHARE",
    [race.rows[0].fk_species_id],
  );
  return result.rows[0]?.name;
};

const createRescueSubType = async (client, type, rescueId, data) => {
  const inserts = {
    cat: {
      text: /* SQL */ `INSERT INTO rescue_cats
        (fk_rescue_id, chipped, grooming, outdoor)
        VALUES ($1, $2, $3, $4)
        RETURNING chipped, grooming, outdoor`,
      values: [rescueId, data.chipped, data.grooming, data.outdoor],
    },
    dog: {
      text: /* SQL */ `INSERT INTO rescue_dogs
        (fk_rescue_id, chipped, grooming, activity_level, living_space)
        VALUES ($1, $2, $3, $4, $5)
        RETURNING chipped, grooming, activity_level, living_space`,
      values: [
        rescueId,
        data.chipped,
        data.grooming,
        data.activity_level,
        data.living_space,
      ],
    },
    rodent: {
      text: /* SQL */ `INSERT INTO rescue_rodents
        (fk_rescue_id, chipped, grooming, outdoor)
        VALUES ($1, $2, $3, $4)
        RETURNING chipped, grooming, outdoor`,
      values: [rescueId, data.chipped, data.grooming, data.outdoor],
    },
    fish: {
      text: /* SQL */ `INSERT INTO rescue_fish
        (fk_rescue_id, outdoor)
        VALUES ($1, $2)
        RETURNING outdoor`,
      values: [rescueId, data.outdoor],
    },
    bird: {
      text: /* SQL */ `INSERT INTO rescue_birds
        (fk_rescue_id, outdoor)
        VALUES ($1, $2)
        RETURNING outdoor`,
      values: [rescueId, data.outdoor],
    },
  };

  const insert = inserts[type];
  if (!insert) {
    throw new Error(`Unknown rescue subtype: ${type}`);
  }

  const result = await client.query(insert);
  return result.rows[0];
};

const columns = [
  "name", "arrival_date", "sex", "sterile", "img", "price", "weight",
  "color", "birthday_date", "tame", "child_friendly", "other_animals",
  "fk_dependant_on_other_rescue_id", "fk_race_id", "fk_location_id",
  "fk_status_id", "notes",
];

const rescueValues = (rescueData) => columns.map((column) =>
  column === "fk_dependant_on_other_rescue_id"
    ? rescueData.fk_dependent_on_other_rescue_id
    : rescueData[column],
);

const writeRescue = async (rescueData, validateSubType, id) => {
  const client = await pool.connect();

  try {
    await client.query("BEGIN");
    const subType = await validateSubType(rescueData, client);

    const values = rescueValues(rescueData);
    const result = id === undefined
      ? await client.query(
        `INSERT INTO rescues (${columns.join(", ")})
         VALUES (${columns.map((_, index) => `$${index + 1}`).join(", ")})
         RETURNING *`,
        values,
      )
      : await client.query(
        `UPDATE rescues SET ${columns.map((column, index) => `${column} = $${index + 1}`).join(", ")}
         WHERE id = $${columns.length + 1} RETURNING *`,
        [...values, id],
      );

    const rescue = result.rows[0];
    if (!rescue) {
      await client.query("COMMIT");
      return undefined;
    }

    if (id !== undefined) {
      for (const table of ["rescue_cats", "rescue_dogs", "rescue_rodents", "rescue_fish", "rescue_birds"]) {
        await client.query(`DELETE FROM ${table} WHERE fk_rescue_id = $1`, [id]);
      }
    }

    const subTypeData = subType
      ? await createRescueSubType(client, subType.type, rescue.id, subType.data)
      : {};

    await client.query("COMMIT");
    return {...rescue, ...subTypeData};
  } catch (error) {
    await client.query("ROLLBACK");
    if (error.code === "23503" || error.code === "22003") {
      error.statusCode = 400;
    }
    throw error;
  } finally {
    client.release();
  }
};

export const createRescue = (rescueData, validateSubType) =>
  writeRescue(rescueData, validateSubType);

export const updateRescue = (id, rescueData, validateSubType) =>
  writeRescue(rescueData, validateSubType, id);

export const deleteRescue = async (id) => {
  try {
    const result = await pool.query("DELETE FROM rescues WHERE id = $1 RETURNING id", [id]);
    return result.rows[0];
  } catch (error) {
    if (error.code === "23503") {
      error.statusCode = 409;
      error.message = "Rescue is referenced by other records";
    }
    throw error;
  }
};

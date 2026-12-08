import {pool} from "../../db.js";

export const getAllRescues = async () => {
  const result = await pool.query("SELECT * FROM rescues");
  return result.rows;
};

export const getRescueById = async (id) => {
  const result = await pool.query("SELECT * FROM rescues WHERE id = $1", [id]);
  return result.rows[0];
};

export const getSpeciesByRaceId = async (raceId) => {
  const result = await pool.query(
    /* SQL */
    `SELECT species.name
     FROM races
     JOIN species ON species.id = races.fk_species_id
     WHERE races.id = $1`,
    [raceId],
  );
  return result.rows[0]?.name;
};

const createRescueExpansion = async (client, type, rescueId, data) => {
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
    return {};
  }

  const result = await client.query(insert);
  return result.rows[0];
};

export const createRescue = async (rescueData, expansion) => {
  const client = await pool.connect();

  try {
    await client.query("BEGIN");

    const result = await client.query(
      /* SQL */
      `INSERT INTO rescues (
        name,
        arrival_date,
        sex,
        sterile,
        img,
        price,
        weight,
        color,
        birthday_date,
        tame,
        child_friendly,
        other_animals,
        fk_dependant_on_other_rescue_id,
        fk_race_id,
        fk_location_id,
        fk_status_id,
        notes
      )
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17)
      RETURNING *`,
      [
        rescueData.name,
        rescueData.arrival_date,
        rescueData.sex,
        rescueData.sterile,
        rescueData.img,
        rescueData.price,
        rescueData.weight,
        rescueData.color,
        rescueData.birthday_date,
        rescueData.tame,
        rescueData.child_friendly,
        rescueData.other_animals,
        rescueData.fk_dependent_on_other_rescue_id,
        rescueData.fk_race_id,
        rescueData.fk_location_id,
        rescueData.fk_status_id,
        rescueData.notes,
      ],
    );

    const rescue = result.rows[0];
    const expansionData = expansion
      ? await createRescueExpansion(
          client,
          expansion.type,
          rescue.id,
          expansion.data,
        )
      : {};

    await client.query("COMMIT");
    return {...rescue, ...expansionData};
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
};

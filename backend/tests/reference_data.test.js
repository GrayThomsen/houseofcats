import {after, before, test} from "node:test";
import assert from "node:assert/strict";
import express from "express";
import {pool} from "../db.js";
import rescuesRouter from "../api/rescues/router.js";
import speciesRouter from "../api/species/router.js";
import racesRouter from "../api/races/router.js";
import vaccinesRouter from "../api/vaccines/router.js";
import statusesRouter from "../api/statuses/router.js";
import healthVisitsRouter from "../api/health_visits/router.js";
import healthVisitsVaccinesRouter from "../api/health_visits_vaccines/router.js";
import errorHandler from "../errors/errorhandler.js";

let client;
let server;
let baseUrl;
const originalQuery = pool.query;
const originalConnect = pool.connect;

const request = async (path, method = "GET", body) => {
  const response = await fetch(`${baseUrl}${path}`, {
    method,
    headers: body === undefined ? undefined : {"content-type": "application/json"},
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  return {status: response.status, body: response.status === 204 ? undefined : await response.json()};
};

before(async () => {
  client = await pool.connect();
  await client.query(`
    CREATE TEMP TABLE species (id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY, name varchar(255) NOT NULL);
    CREATE TEMP TABLE races (id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY, name varchar(255), fk_species_id integer NOT NULL REFERENCES species);
    CREATE TEMP TABLE statuses (id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY, title varchar(50) NOT NULL);
    CREATE TEMP TABLE vaccines (id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY, title varchar(255), made_for_fk_species integer NOT NULL REFERENCES species);
    CREATE TEMP TABLE locations (id integer PRIMARY KEY);
    CREATE TEMP TABLE rescues (
      id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY, name varchar(255) NOT NULL,
      arrival_date date NOT NULL, sex varchar(20) NOT NULL, sterile boolean, img text,
      price numeric, weight numeric(10,2), color text NOT NULL, birthday_date date,
      tame boolean, child_friendly boolean, other_animals boolean,
      fk_dependant_on_other_rescue_id integer REFERENCES rescues, fk_race_id integer REFERENCES races,
      fk_location_id integer NOT NULL REFERENCES locations, fk_status_id integer NOT NULL REFERENCES statuses, notes text
    );
    CREATE TEMP TABLE rescue_cats (fk_rescue_id integer PRIMARY KEY REFERENCES rescues ON DELETE CASCADE, chipped boolean, grooming boolean, outdoor boolean);
    CREATE TEMP TABLE rescue_dogs (fk_rescue_id integer PRIMARY KEY REFERENCES rescues ON DELETE CASCADE, chipped boolean, grooming boolean, activity_level varchar(50), living_space varchar(30));
    CREATE TEMP TABLE rescue_rodents (fk_rescue_id integer PRIMARY KEY REFERENCES rescues ON DELETE CASCADE, chipped boolean, grooming boolean, outdoor boolean);
    CREATE TEMP TABLE rescue_fish (fk_rescue_id integer PRIMARY KEY REFERENCES rescues ON DELETE CASCADE, outdoor boolean);
    CREATE TEMP TABLE rescue_birds (fk_rescue_id integer PRIMARY KEY REFERENCES rescues ON DELETE CASCADE, outdoor boolean);
    CREATE TEMP TABLE health_visits (
      id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY, fk_rescue_id integer REFERENCES rescues,
      created_date timestamp NOT NULL, title varchar(255) NOT NULL, note text, updated_date timestamp
    );
    CREATE TEMP TABLE health_visits_vaccines (
      fk_health_visit_id integer NOT NULL REFERENCES health_visits,
      fk_vaccine_id integer NOT NULL REFERENCES vaccines, PRIMARY KEY (fk_health_visit_id, fk_vaccine_id)
    );
    INSERT INTO locations VALUES (1);
  `);
  pool.query = client.query.bind(client);
  pool.connect = async () => ({query: client.query.bind(client), release() {}});
  const app = express();
  app.use(express.json(), rescuesRouter, speciesRouter, racesRouter, vaccinesRouter,
    statusesRouter, healthVisitsRouter, healthVisitsVaccinesRouter, errorHandler);
  server = await new Promise((resolve) => {
    const listener = app.listen(0, "127.0.0.1", () => resolve(listener));
  });
  baseUrl = `http://127.0.0.1:${server.address().port}`;
});

after(async () => {
  if (server) await new Promise((resolve, reject) => server.close((error) => error ? reject(error) : resolve()));
  pool.query = originalQuery;
  pool.connect = originalConnect;
  if (client) client.release();
  await pool.end();
});

test("reference data, health visits and vaccine links", async () => {
  for (const path of ["/species", "/races", "/statuses", "/vaccines", "/health-visits"]) {
    assert.deepEqual(await request(path), {status: 200, body: []});
    assert.equal((await request(`${path}/999`)).status, 404);
    assert.equal((await request(`${path}/0`)).status, 400);
    assert.equal((await request(`${path}/999`, "DELETE")).status, 404);
    assert.equal((await request(`${path}?search=a&search=b`)).status, 400);
    assert.equal((await request(path, "POST", {})).status, 400);
  }

  const cat = await request("/species", "POST", {name: "Cat"});
  const dog = await request("/species", "POST", {name: "Dog"});
  assert.equal(cat.status, 201);
  const race = await request("/races", "POST", {name: "Maine Coon", fk_species_id: cat.body.id});
  const status = await request("/statuses", "POST", {title: "Available"});
  const vaccine = await request("/vaccines", "POST", {title: "Rabies", made_for_fk_species: dog.body.id});
  assert.equal(race.status, 201);
  assert.equal(status.status, 201);
  assert.equal(vaccine.status, 201);
  assert.equal((await request(`/species/${cat.body.id}`)).body.name, "Cat");
  assert.equal((await request(`/races/${race.body.id}`)).body.name, "Maine Coon");
  assert.equal((await request(`/statuses/${status.body.id}`)).body.title, "Available");
  assert.equal((await request(`/vaccines/${vaccine.body.id}`)).body.title, "Rabies");
  for (const [path, search] of [
    ["/species", "CAT"], ["/races", "COO"], ["/statuses", "AIL"], ["/vaccines", "BIE"],
  ]) {
    assert.equal((await request(`${path}?search=${search}`)).body.length, 1);
    assert.deepEqual((await request(`${path}?search=%25`)).body, []);
    assert.deepEqual((await request(`${path}?search=_`)).body, []);
  }
  const unnamed = await request("/vaccines", "POST", {title: null, made_for_fk_species: cat.body.id});
  assert.equal(unnamed.status, 201);
  assert.equal((await request("/vaccines?search=rab")).body.length, 1);
  assert.equal((await request(`/vaccines/${unnamed.body.id}`, "DELETE")).status, 204);
  assert.equal((await request("/statuses", "POST", {title: "a".repeat(51)})).status, 400);
  assert.equal((await request("/vaccines", "POST", {title: "X", made_for_fk_species: 999})).status, 400);
  assert.equal((await request(`/species/${dog.body.id}`, "PUT", {name: "Doggy"})).status, 200);
  assert.equal((await request(`/races/${race.body.id}`, "PUT", {name: "Coon", fk_species_id: cat.body.id})).status, 200);
  assert.equal((await request(`/statuses/${status.body.id}`, "PUT", {title: "Ready"})).status, 200);
  assert.equal((await request(`/vaccines/${vaccine.body.id}`, "PUT", {title: "Rabies shot", made_for_fk_species: dog.body.id})).status, 200);
  assert.equal((await request("/statuses/999", "PUT", {title: "Missing"})).status, 404);

  const rescue = await request("/rescues", "POST", {
    name: "Mille", arrival_date: "2026-10-01", sex: "Female", sterile: null, img: null,
    price: null, weight: null, color: "Black", birthday_date: null, tame: null,
    child_friendly: null, other_animals: null, fk_dependent_on_other_rescue_id: null,
    fk_race_id: race.body.id, fk_location_id: 1, fk_status_id: status.body.id,
    notes: null, chipped: true, grooming: false, outdoor: true,
  });
  assert.equal(rescue.status, 201);
  assert.equal((await request(`/species/${cat.body.id}`, "PUT", {name: "Feline"})).status, 200);
  assert.equal((await request(`/races/${race.body.id}`, "PUT", {name: "Coon", fk_species_id: dog.body.id})).status, 200);
  assert.equal((await request(`/species/${cat.body.id}`)).body.name, "Feline");
  assert.equal((await request(`/races/${race.body.id}`)).body.fk_species_id, dog.body.id);
  assert.equal((await request(`/races/${race.body.id}`, "PUT", {name: "New name", fk_species_id: cat.body.id})).status, 200);
  assert.equal((await request(`/species/${cat.body.id}`, "PUT", {name: "Cat"})).status, 200);
  assert.equal((await request(`/species/${cat.body.id}`, "DELETE")).status, 409);
  assert.equal((await request(`/statuses/${status.body.id}`, "DELETE")).status, 409);
  const {id: rescueId, fk_dependant_on_other_rescue_id, ...rescueValues} = rescue.body;
  const rescueUpdate = {
    ...rescueValues, name: "Mille updated",
    fk_dependent_on_other_rescue_id: fk_dependant_on_other_rescue_id,
  };
  assert.equal((await request(`/rescues/${rescueId}`, "PUT", rescueUpdate)).status, 200);
  assert.equal((await request(`/rescues/${rescueId}`)).body.outdoor, true);

  const visitBody = {
    fk_rescue_id: rescue.body.id, created_date: "2026-12-01T10:30:00",
    title: "Checkup", note: "Annual", updated_date: null,
  };
  const visit = await request("/health-visits", "POST", visitBody);
  assert.equal(visit.status, 201);
  assert.equal(visit.body.created_date, "2026-12-01T10:30:00");
  assert.equal((await request(`/health-visits/${visit.body.id}`)).body.note, "Annual");
  assert.equal((await request(`/health-visits?rescue_id=${rescue.body.id}&search=ANNU`)).body.length, 1);
  assert.deepEqual((await request(`/health-visits?rescue_id=${rescue.body.id}&search=%25`)).body, []);
  assert.equal((await request("/health-visits?rescue_id=bad")).status, 400);
  assert.equal((await request("/health-visits?rescue_id=1&rescue_id=2")).status, 400);
  assert.equal((await request("/health-visits", "POST", {...visitBody, created_date: 123})).status, 400);
  assert.equal((await request("/health-visits", "POST", {...visitBody, created_date: "not a date"})).status, 400);
  assert.equal((await request(`/health-visits/${visit.body.id}`, "PUT", {...visitBody, note: "Updated"})).body.note, "Updated");

  const linkPath = `/health-visits/${visit.body.id}/vaccines`;
  assert.equal((await request(linkPath, "POST", {fk_vaccine_id: vaccine.body.id})).status, 201);
  assert.equal((await request(linkPath, "POST", {fk_vaccine_id: vaccine.body.id})).status, 409);
  assert.equal((await request(linkPath, "POST", {fk_vaccine_id: 999})).status, 400);
  assert.equal((await request(linkPath, "POST", {fk_vaccine_id: "1"})).status, 400);
  assert.equal((await request(linkPath)).body[0].id, vaccine.body.id);
  assert.equal((await request("/health-visits/999/vaccines")).status, 404);
  assert.equal((await request(`/health-visits/${visit.body.id}`, "DELETE")).status, 409);
  assert.equal((await request(`/vaccines/${vaccine.body.id}`, "DELETE")).status, 409);
  assert.equal((await request(`${linkPath}/${vaccine.body.id}`, "DELETE")).status, 204);
  assert.equal((await request(`${linkPath}/${vaccine.body.id}`, "DELETE")).status, 404);
  assert.equal((await request(`/health-visits/${visit.body.id}`, "DELETE")).status, 204);
  assert.equal((await request(`/vaccines/${vaccine.body.id}`, "DELETE")).status, 204);
  assert.equal((await request(`/rescues/${rescue.body.id}`, "DELETE")).status, 204);
  assert.equal((await request(`/races/${race.body.id}`, "PUT", {name: "Moved", fk_species_id: dog.body.id})).status, 200);
  assert.equal((await request(`/species/${cat.body.id}`, "PUT", {name: "Feline"})).status, 200);
  assert.equal((await request(`/races/${race.body.id}`, "DELETE")).status, 204);
  assert.equal((await request(`/statuses/${status.body.id}`, "DELETE")).status, 204);
  assert.equal((await request(`/species/${cat.body.id}`, "DELETE")).status, 204);
  assert.equal((await request(`/species/${dog.body.id}`, "DELETE")).status, 204);
});

test("rescue subtype CRUD, validation and rollback", async () => {
  const status = (await request("/statuses", "POST", {title: "Available"})).body;
  const races = {};
  for (const name of ["Kat", "Hund", "GnAvEr", "Fisk", "Fugl", "Other"]) {
    const species = (await request("/species", "POST", {name})).body;
    races[name] = (await request("/races", "POST", {name, fk_species_id: species.id})).body.id;
  }
  const base = {
    name: "Rescue", arrival_date: "2026-10-01", sex: "Unknown", sterile: null, img: null,
    price: null, weight: null, color: "Brown", birthday_date: null, tame: null,
    child_friendly: null, other_animals: null, fk_dependent_on_other_rescue_id: null,
    fk_location_id: 1, fk_status_id: status.id, notes: "Friendly",
  };
  const types = [
    {name: "Kat", fields: {chipped: true, grooming: false, outdoor: true}},
    {name: "Hund", fields: {chipped: true, grooming: false, activity_level: "High", living_space: "House"}},
    {name: "GnAvEr", fields: {chipped: false, grooming: true, outdoor: false}},
    {name: "Fisk", fields: {outdoor: false}},
    {name: "Fugl", fields: {outdoor: true}},
    {name: "Other", fields: {}},
  ];

  for (const {name, fields} of types) {
    const created = await request("/rescues", "POST", {...base, fk_race_id: races[name], ...fields});
    assert.equal(created.status, 201);
    const read = await request(`/rescues/${created.body.id}`);
    for (const [field, value] of Object.entries(fields)) {
      assert.equal(created.body[field], value);
      assert.equal(read.body[field], value);
    }
    assert.equal((await request(`/rescues/${created.body.id}`, "DELETE")).status, 204);
  }

  const cat = {...base, fk_race_id: races.Kat, chipped: true, grooming: false, outdoor: true};
  assert.equal((await request("/rescues", "POST", {...cat, arrival_date: null})).status, 400);
  assert.equal((await request("/rescues", "POST", {...cat, fk_race_id: 999})).status, 400);
  assert.equal((await request("/rescues", "POST", {...cat, fk_race_id: null})).status, 400);
  assert.equal((await request("/rescues", "POST", {...cat, fk_race_id: races.Other})).status, 400);
  assert.equal((await request("/rescues", "POST", {...cat, chipped: "yes"})).status, 400);
  const {outdoor, ...withoutOutdoor} = cat;
  assert.equal((await request("/rescues", "POST", withoutOutdoor)).status, 400);

  const created = await request("/rescues", "POST", cat);
  const id = created.body.id;
  assert.equal((await request("/rescues?search=FRIEND")).body.length, 1);
  assert.deepEqual((await request("/rescues?search=%25")).body, []);
  const dog = {...base, fk_race_id: races.Hund, chipped: false, grooming: true, activity_level: "High", living_space: "House"};
  const updated = await request(`/rescues/${id}`, "PUT", dog);
  assert.equal(updated.status, 200);
  assert.equal(updated.body.activity_level, "High");
  assert.equal((await client.query("SELECT * FROM rescue_cats WHERE fk_rescue_id = $1", [id])).rowCount, 0);
  assert.equal((await request(`/rescues/${id}`, "PUT", {...dog, activity_level: "x".repeat(51)})).status, 400);
  assert.equal((await request(`/rescues/${id}`)).body.activity_level, "High");
  assert.equal((await request(`/rescues/${id}`, "PUT", {...base, fk_race_id: null})).status, 200);
  assert.equal((await client.query("SELECT * FROM rescue_dogs WHERE fk_rescue_id = $1", [id])).rowCount, 0);
  assert.equal((await request(`/rescues/${id}`, "DELETE")).status, 204);
  assert.equal((await request(`/rescues/${id}`)).status, 404);
});

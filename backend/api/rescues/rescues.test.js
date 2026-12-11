import {after, before, test} from "node:test";
import assert from "node:assert/strict";
import express from "express";
import {pool} from "../../db.js";
import router from "./router.js";
import errorHandler from "../../errors/errorhandler.js";

let client;
let server;
let baseUrl;
const originalQuery = pool.query;
const originalConnect = pool.connect;

const cat = {
  name: "Mille",
  arrival_date: "2026-10-01",
  sex: "Female",
  sterile: true,
  img: null,
  price: 100,
  weight: 4.5,
  color: "Black",
  birthday_date: null,
  tame: true,
  child_friendly: true,
  other_animals: true,
  fk_dependent_on_other_rescue_id: null,
  fk_race_id: 1,
  fk_location_id: 1,
  fk_status_id: 1,
  notes: "Quiet and friendly",
  chipped: true,
  grooming: false,
  outdoor: false,
};

const request = async (path, method = "GET", body) => {
  const response = await fetch(`${baseUrl}${path}`, {
    method,
    headers: body === undefined ? undefined : {"content-type": "application/json"},
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  return {
    status: response.status,
    body: response.status === 204 ? undefined : await response.json(),
  };
};

before(async () => {
  client = await pool.connect();
  await client.query(`
    CREATE TEMP TABLE species (id integer PRIMARY KEY, name text NOT NULL);
    CREATE TEMP TABLE races (id integer PRIMARY KEY, name text, fk_species_id integer REFERENCES species);
    CREATE TEMP TABLE locations (id integer PRIMARY KEY);
    CREATE TEMP TABLE statuses (id integer PRIMARY KEY);
    CREATE TEMP TABLE rescues (
      id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
      name varchar(255) NOT NULL, arrival_date date NOT NULL, sex varchar(20) NOT NULL,
      sterile boolean, img text, price numeric, weight numeric(10,2), color text NOT NULL,
      birthday_date date, tame boolean, child_friendly boolean, other_animals boolean,
      fk_dependant_on_other_rescue_id integer REFERENCES rescues,
      fk_race_id integer REFERENCES races, fk_location_id integer NOT NULL REFERENCES locations,
      fk_status_id integer NOT NULL REFERENCES statuses, notes text
    );
    CREATE TEMP TABLE rescue_cats (fk_rescue_id integer PRIMARY KEY REFERENCES rescues ON DELETE CASCADE, chipped boolean, grooming boolean, outdoor boolean);
    CREATE TEMP TABLE rescue_dogs (fk_rescue_id integer PRIMARY KEY REFERENCES rescues ON DELETE CASCADE, chipped boolean, grooming boolean, activity_level varchar(50), living_space varchar(30));
    CREATE TEMP TABLE rescue_rodents (fk_rescue_id integer PRIMARY KEY REFERENCES rescues ON DELETE CASCADE, chipped boolean, grooming boolean, outdoor boolean);
    CREATE TEMP TABLE rescue_fish (fk_rescue_id integer PRIMARY KEY REFERENCES rescues ON DELETE CASCADE, outdoor boolean);
    CREATE TEMP TABLE rescue_birds (fk_rescue_id integer PRIMARY KEY REFERENCES rescues ON DELETE CASCADE, outdoor boolean);
    CREATE TEMP TABLE adoptions (fk_rescue_id integer REFERENCES rescues);
    INSERT INTO species VALUES (1, 'Cat'), (2, 'Dog');
    INSERT INTO races VALUES (1, 'Maine Coon', 1), (2, 'Collie', 2);
    INSERT INTO locations VALUES (1);
    INSERT INTO statuses VALUES (1);
  `);
  pool.query = client.query.bind(client);
  pool.connect = async () => ({query: client.query.bind(client), release() {}});

  const app = express();
  app.use(express.json(), router, errorHandler);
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

test("rescue CRUD, substring search and subtype changes", async () => {
  assert.deepEqual(await request("/rescues"), {status: 200, body: []});
  const created = await request("/rescues", "POST", cat);
  assert.equal(created.status, 201);
  assert.equal(created.body.chipped, true);
  const id = created.body.id;
  assert.equal((await request(`/rescues/${id}`)).body.outdoor, false);

  for (const search of ["ILL", "black", "FRIEND", "coon", "CAT"]) {
    const result = await request(`/rescues?search=${search}`);
    assert.equal(result.status, 200);
    assert.deepEqual(result.body.map((rescue) => rescue.id), [id]);
  }
  assert.deepEqual((await request("/rescues?search=%25")).body, []);
  assert.deepEqual((await request("/rescues?search=_")).body, []);
  assert.deepEqual((await request("/rescues?search=notfound")).body, []);
  assert.equal((await request("/rescues?search=a&search=b")).status, 400);

  const {outdoor, ...common} = cat;
  const dog = {...common, fk_race_id: 2, activity_level: "High", living_space: "House"};
  const updated = await request(`/rescues/${id}`, "PUT", dog);
  assert.equal(updated.status, 200);
  assert.equal(updated.body.activity_level, "High");
  const readDog = await request(`/rescues/${id}`);
  assert.equal(readDog.body.living_space, "House");
  assert.equal("outdoor" in readDog.body, false);
  assert.equal((await client.query("SELECT * FROM rescue_cats")).rowCount, 0);

  assert.equal((await request(`/rescues/${id}`, "PUT", {...dog, fk_location_id: 999})).status, 400);
  assert.equal((await request(`/rescues/${id}`)).body.activity_level, "High");
  assert.equal((await request(`/rescues/${id}`, "PUT", {...dog, outdoor: true})).status, 400);
  assert.equal((await request(`/rescues/${id}`, "PUT", {name: "Incomplete"})).status, 400);
  assert.equal((await request("/rescues", "POST", {...cat, fk_race_id: 999})).status, 400);
  assert.equal((await request("/rescues", "POST", {...cat, fk_race_id: 2147483648})).status, 400);
  assert.equal((await request("/rescues", "POST", {...cat, fk_race_id: null})).status, 400);
  assert.equal((await request("/rescues/999", "PUT", dog)).status, 404);
  assert.equal((await request("/rescues/nope")).status, 400);
  assert.equal((await request("/rescues/2147483648", "DELETE")).status, 400);

  const {chipped, grooming, activity_level, living_space, ...withoutSubtype} = dog;
  assert.equal((await request(`/rescues/${id}`, "PUT", {...withoutSubtype, fk_race_id: null})).status, 200);
  assert.equal((await client.query("SELECT * FROM rescue_dogs")).rowCount, 0);
  assert.equal("chipped" in (await request(`/rescues/${id}`)).body, false);
  assert.equal((await request(`/rescues/${id}`, "PUT", dog)).status, 200);

  await client.query("INSERT INTO adoptions VALUES ($1)", [id]);
  assert.equal((await request(`/rescues/${id}`, "DELETE")).status, 409);
  await client.query("DELETE FROM adoptions WHERE fk_rescue_id = $1", [id]);
  assert.equal((await request(`/rescues/${id}`, "DELETE")).status, 204);
  assert.equal((await request(`/rescues/${id}`)).status, 404);
  assert.equal((await request(`/rescues/${id}`, "DELETE")).status, 404);
  assert.equal((await client.query("SELECT * FROM rescue_dogs")).rowCount, 0);
});

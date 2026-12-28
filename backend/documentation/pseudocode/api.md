# Locations endpoints

- `GET /locations` returnerer alle lokationer som en liste.
- `GET /locations/:id` returnerer én lokation eller 404, hvis den ikke findes.
- `GET /locations/:id/staff` returnerer lokationens medarbejdere som en liste.
- `GET /locations/:id/rescues` returnerer lokationens dyr som en liste.
- De to sidste endpoints returnerer 404, hvis lokationen ikke findes, og en tom liste, hvis den ikke har tilknyttede poster.

# Staff endpoints

- `GET /staff` returnerer alle medarbejdere som en liste.
- `GET /staff/:id` returnerer én medarbejder eller 404, hvis den ikke findes.
- `GET /staff/:id/roles` returnerer medarbejderens roller som en liste eller 404, hvis medarbejderen ikke findes.
- `POST /staff` opretter en medarbejder og returnerer den med status 201.
- `PUT /staff/:id` opdaterer en medarbejder eller returnerer 404, hvis den ikke findes.
- `DELETE /staff/:id` sletter en medarbejder og returnerer 204 eller 404, hvis den ikke findes.
- POST og PUT kræver felterne fra `dto/staff_schemas/createStaff.dto.js`. Ugyldige data giver 400; databasekonflikter kan give 409.

# Rescue endpoints

- `POST /rescues` creates a rescue and returns it with status 201.
- `GET /rescues` returns an array, including an empty array when there are no matches.
  `GET /rescues?search=text` filters by a case-insensitive, literal substring of
  the name, sex, color, notes, race name, or species name.
- `GET /rescues?species_id=1&race_id=2&location_id=3` supports positive-integer
  filters for species, race, and location. Filters can be combined.
- `GET /rescues/:id` returns a rescue, or 404 if it does not exist.
- `PUT /rescues/:id` replaces a rescue using the same complete body as POST and
  returns the updated rescue. Species-specific fields are replaced as well.
- `DELETE /rescues/:id` returns 204 on deletion, 404 if absent, or 409 if
  referenced by an adoption, health visit, or another rescue.

POST and PUT require all common fields in `dto/rescue_schemas/createRescue.dto.js`,
including nullable fields. The request and response use the database column name
`fk_dependant_on_other_rescue_id`. `fk_race_id` is required because species is
derived from the race. A rescue does not require a subtype record. If subtype
fields are supplied for a cat, dog, rodent, fish, or bird, the complete set for
that subtype is required. Other species do not accept subtype fields.
Reads and writes include the applicable species-specific fields in the response.
The DTOs check required fields and basic types; PostgreSQL enforces column sizes
and foreign keys. Rescue and subtype writes are saved together in a transaction.

# Reference data and health visits

The `/species`, `/races`, `/vaccines`, `/statuses`, and `/health-visits`
collections each support `POST`, `GET` (list), `GET /:id`, `PUT /:id` (complete
replacement), and `DELETE /:id`. Lists return arrays; `?search=text` searches
the name or title (and also the note for health visits), using case-insensitive
literal substring matching. For health visits, `?rescue_id=1` filters by rescue.
Races support `?species_id=1`, and vaccines support `?species_id=1`.
Missing records return 404, invalid input or references return 400, and deleting
a referenced record returns 409. Successful deletes return 204.

POST and PUT bodies:

- Species: `{"name":"Cat"}`
- Race: `{"name":"Maine Coon","fk_species_id":1}`
- Vaccine: `{"title":"Rabies","made_for_fk_species":1}`
- Adoption status: `{"title":"Available"}`
- Health visit: `{"fk_rescue_id":1,"created_date":"2026-12-01","title":"Checkup","note":null}`

Health visit dates are PostgreSQL `DATE` values. Send them as `YYYY-MM-DD`.
`updated_date` is maintained by the database and is not accepted in request
bodies. All listed body fields are required, including nullable `note`.

Species names and race species can be changed even when rescues use them.
This does not migrate rescue subtype records; such changes may make existing
rescues inconsistent with their species.

Vaccines administered during a visit are managed via:

- `GET /health-visits/:id/vaccines`: list vaccines, or 404 for a missing visit.
- `POST /health-visits/:id/vaccines`: link `{"fk_vaccine_id":1}`; returns 201,
  400 for a missing referenced record, or 409 for a duplicate.
- `DELETE /health-visits/:id/vaccines/:vaccineId`: remove a link; returns 204
  or 404 if the link does not exist.

These links record what was given. The backend rejects a vaccine whose species
does not match the rescue species. A vaccine or visit with links cannot be
deleted until links are removed.

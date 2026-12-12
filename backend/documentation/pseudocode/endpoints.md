# Rescue endpoints

- `POST /rescues` creates a rescue and returns it with status 201.
- `GET /rescues` returns an array, including an empty array when there are no matches.
  `GET /rescues?search=text` filters by a case-insensitive, literal substring of
  the name, sex, color, notes, race name, or species name.
- `GET /rescues/:id` returns a rescue, or 404 if it does not exist.
- `PUT /rescues/:id` replaces a rescue using the same complete body as POST and
  returns the updated rescue. Species-specific fields are replaced as well.
- `DELETE /rescues/:id` returns 204 on deletion, 404 if absent, or 409 if
  referenced by an adoption, health visit, or another rescue.

POST and PUT require all fields in `dto/rescue_schemas/createRescue.dto.js`,
including nullable fields. Use `fk_dependent_on_other_rescue_id` in requests;
responses use the database column name `fk_dependant_on_other_rescue_id`.
If a race belongs to a cat, dog, rodent, fish, or bird species, its corresponding
species-specific fields are required. The relevant schemas are in
`dto/rescue_schemas/`. Other species and a null race do not accept those fields.
Reads and writes include the applicable species-specific fields in the response.
The DTOs check required fields and basic types; PostgreSQL enforces column sizes
and foreign keys. Rescue and subtype writes are saved together in a transaction.

# Reference data and health visits

The `/species`, `/races`, `/vaccines`, `/statuses`, and `/health-visits`
collections each support `POST`, `GET` (list), `GET /:id`, `PUT /:id` (complete
replacement), and `DELETE /:id`. Lists return arrays; `?search=text` searches
the name or title (and also the note for health visits), using case-insensitive
literal substring matching. For health visits, `?rescue_id=1` filters by rescue.
Missing records return 404, invalid input or references return 400, and deleting
a referenced record returns 409. Successful deletes return 204.

POST and PUT bodies:

- Species: `{"name":"Cat"}`
- Race: `{"name":"Maine Coon","fk_species_id":1}`
- Vaccine: `{"title":"Rabies","made_for_fk_species":1}` (`title` may be null)
- Adoption status: `{"title":"Available"}`
- Health visit: `{"fk_rescue_id":1,"created_date":"2026-12-01T10:30:00","title":"Checkup","note":null,"updated_date":null}`

Health visit `fk_rescue_id` and `updated_date` may be null. Timestamps are stored
without a time zone; send local timestamps without `Z` or an offset, since
PostgreSQL ignores time zone information for these columns. All listed body
fields are required, including nullable fields. PostgreSQL enforces column
lengths and foreign key constraints.

Species names and race species can be changed even when rescues use them.
This does not migrate rescue subtype records; such changes may make existing
rescues inconsistent with their species.

Vaccines administered during a visit are managed via:

- `GET /health-visits/:id/vaccines`: list vaccines, or 404 for a missing visit.
- `POST /health-visits/:id/vaccines`: link `{"fk_vaccine_id":1}`; returns 201,
  400 for a missing referenced record, or 409 for a duplicate.
- `DELETE /health-visits/:id/vaccines/:vaccineId`: remove a link; returns 204
  or 404 if the link does not exist.

These links record what was given; vaccine species is not enforced against the
rescue. A vaccine or visit with links cannot be deleted until links are removed.

To run the integration test, configure the backend database connection and run
`node --test tests/reference_data.test.js` from the backend
directory. It uses temporary tables on one connection and does not change
application data.

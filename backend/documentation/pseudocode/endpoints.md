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

To run the rescue integration test, configure the backend database connection
and run `node --test api/rescues/rescues.test.js` from the backend directory.
The test uses temporary tables on one connection and does not change application data.

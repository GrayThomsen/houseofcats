# API-beskrivelse

Backend kører normalt på `http://localhost:3000`. Request og respons er JSON,
medmindre andet er angivet.

## Dyr

| Metode | Endpoint | Beskrivelse |
| --- | --- | --- |
| `POST` | `/rescues` | Opretter et dyr. |
| `GET` | `/rescues` | Henter dyr og paginationsdata. |
| `GET` | `/rescues/:id` | Henter ét dyr. |
| `PUT` | `/rescues/:id` | Erstatter et dyr og dets artsdata. |
| `DELETE` | `/rescues/:id` | Sletter et dyr. |

`GET /rescues` understøtter:

- `search`: søger uden forskel på store og små bogstaver i navn, køn, farve,
  noter, race, art, lokation og afhængigt dyr.
- `species_id`, `race_id`, `location_id`: positive heltalsfiltre, der kan
  kombineres.
- `page`: side, standard 1.
- `page_size`: antal pr. side, standard 10 og maksimum 100.

Responsen har formen:

```json
{
  "rescues": [],
  "pagination": {
    "page": 1,
    "pageSize": 10,
    "total": 0,
    "totalPages": 0
  }
}
```

POST og PUT kræver alle fælles felter fra
`backend/dto/rescue_schemas/createRescue.dto.js`, også felter der kan være
`null`. Arten bestemmes gennem `fk_race_id`. Hvis artspecifikke felter bruges,
skal hele feltsættet for den valgte art medsendes.

## Kategoridata

`/species`, `/races`, `/vaccines` og `/statuses` understøtter:

- `POST /ressource`
- `GET /ressource`
- `GET /ressource/:id`
- `PUT /ressource/:id`
- `DELETE /ressource/:id`

Lister understøtter `search`. Racer og vacciner understøtter desuden
`species_id`.

## Sundhedsbesøg og vacciner

`/health_visits` understøtter CRUD. Listen understøtter `search` og
`rescue_id`.

Vacciner på et besøg håndteres med:

- `GET /health_visits/:id/vaccines`
- `POST /health_visits/:id/vaccines` med `fk_vaccine_id`
- `DELETE /health_visits/:id/vaccines/:vaccineId`

Backend afviser vacciner, som ikke passer til dyrets art.

## Kunder og blacklist

- `GET/POST /customers`
- `GET/PUT/DELETE /customers/:id`
- `GET/POST /customers/blacklist`
- `GET/DELETE /customers/blacklist/:id`

Oprettelse af kunde inkluderer et indlejret adresseobjekt.

## Medarbejdere og lokationer

- `GET/POST /staff`
- `GET/PUT/DELETE /staff/:id`
- `GET /staff/:id/roles`
- `GET /locations`
- `GET /locations/:id`
- `GET /locations/:id/staff`
- `GET /locations/:id/rescues`

## Fejlsvar

| Status | Betydning |
| --- | --- |
| `400` | Ugyldig request, DTO eller databaseværdi. |
| `404` | Ressourcen blev ikke fundet. |
| `409` | En relation eller dublet forhindrer handlingen. |
| `500` | Uventet serverfejl. |

Vellykket sletning returnerer normalt `204` uden responsindhold.

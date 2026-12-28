# Databasestruktur

Den samlede databaseopsætning findes i
[`The_Whole_Shabang.sql`](../migrations/The_Whole_Shabang.sql).

## Hovedtabeller

- `rescues` – dyr og deres fælles oplysninger.
- `rescue_cat`, `rescue_dog`, `rescue_rodent`, `rescue_fish` og
  `rescue_bird` – artspecifikke oplysninger.
- `species` og `races` – art og race.
- `locations` og `addresses` – internatets lokationer og adresser.
- `customers` og `blacklist` – kunder og blacklist.
- `adoptions` og `statuses` – adoptionsforløb og status.
- `health_visits` og `vaccines` – sundhedsbesøg og vacciner.
- `staff` og `roles` – medarbejdere og roller.

## Relationer

- En race tilhører én art.
- Et dyr tilhører én race og én lokation.
- Artspecifikke tabeller refererer én-til-én til et dyr.
- En kunde har én adresse, og en lokation har én adresse.
- En adoption forbinder et dyr, en kunde og en status.
- Et sundhedsbesøg tilhører ét dyr.
- `health_visits_vaccines` håndterer mange-til-mange-relationen mellem
  sundhedsbesøg og vacciner.
- En medarbejder har en lokation via `staff.fk_location_id`.
- `staff_locations` og `staff_roles` håndterer yderligere medarbejderrelationer.

## Vigtige begrænsninger

Et dyr kan ikke afhænge af sig selv. Adoptionsslutdato skal være senere end
startdatoen, og løn samt adoptionspris må ikke være negative.
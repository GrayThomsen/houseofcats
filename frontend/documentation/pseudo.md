# Frontend – pseudokode

## Router og layout

- Start applikationen med en browser-router.
- Vis et fælles layout med header, hovedindhold og footer.
- Vis den relevante side ud fra URL'en, fx dashboard, kunder eller lokationer.
- Brug kundens ID i URL'en til at åbne redigering af den specifikke kunde.

## Komponenter og moduler

- Lad hver side stå for sidens data, tilstand og handlinger.
- Lad listekomponenter modtage data som props og vise dem.
- Genbrug fælles komponenter, fx knapper og bekræftelsesdialoger.
- Hold API-kald og præsentation adskilt, hvor det giver mening.

## Hentning af data og fejl

- Når en liste åbnes, hent data fra backendens API.
- Vis en indlæsningsbesked, mens data hentes.
- Hvis API-kaldet fejler, vis en fejlbesked.
- Hvis svaret er tomt, vis en besked om, at der ikke er data.
- Vis først listen, når data er hentet uden fejl.

## Kunder og søgning

- Hent kundelisten fra `GET /customers`.
- Lad søgefeltet gemme brugerens søgetekst.
- Filtrér kunderne efter navn, mens brugeren skriver.
- Vis en besked, hvis ingen kunder matcher søgningen.
- Lad knappen "Opret ny kunde" åbne kundeformularen.
- Lad knappen "Opdater" åbne redigering for kunden med det valgte ID.
- Bed om bekræftelse, før en kunde slettes, og opdatér listen efter sletning.

## Opret og redigér kunde med React Hook Form

- Opret formularens felter med React Hook Form.
- Registrér hvert felt og dets valideringsregler.
- Validér felterne, når brugeren forlader dem, og vis relevante fejlbeskeder.
- Ved oprettelse: send formularens data til `POST /customers`.
- Ved redigering: hent kunden via dens ID og udfyld formularen med de eksisterende data.
- Send ændringerne til `PUT /customers/:id`.
- Vis fejl, hvis gemningen fejler; gå tilbage til kundelisten, når den lykkes.

## Lokationer og andre lister

- Hent lokationer fra `GET /locations`, og vis dem i en liste.
- Vis indlæsnings-, fejl- og tom-liste-beskeder på samme måde som for kunder.

## CORS

- Frontend og backend kører på forskellige adresser/porte under udvikling.
- Backend skal tillade frontendens origin via CORS, så browseren må sende API-kald.
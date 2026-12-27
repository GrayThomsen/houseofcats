# Backenddesign

Backend er opdelt efter API-ressource. Hvert område har separate
router-, controller-, service- og repositoryfiler.

## Lag

1. Routeren registrerer HTTP-metoder og stier.
2. Controlleren validerer query- og request-data og vælger HTTP-status.
3. Servicen håndterer regler, som går på tværs af repositorykald.
4. Repositoryet udfører parameteriserede SQL-forespørgsler.
5. Zod-DTO'er validerer data før en skriveoperation.

## Fejlhåndtering

Global fejlhåndtering sender status, fejltype og besked som JSON. Inputfejl
giver normalt `400`, manglende data `404` og relationkonflikter `409`.

## Ressourcer

API'et indeholder dyr, arter, racer, vacciner, statusser, sundhedsbesøg,
kunder, blacklist, medarbejdere og lokationer.
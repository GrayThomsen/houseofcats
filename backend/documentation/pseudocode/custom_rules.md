# Særlige forretningsregler

## Artspecifikke dyr

Arten udledes fra det valgte race-ID. Kat, hund, gnaver, fisk og fugl kan
modsættes med relevante underfelter. Hvis et underfelt sendes, skal hele
feltsættet for dyrets art være med.

Dyrets fælles data og artspecifikke data gemmes i én database-transaktion.

## Vacciner

En vaccine kan kun tilføjes til et sundhedsbesøg, hvis vaccinen er beregnet til
dyrets art. Samme vaccine kan ikke registreres to gange på samme besøg.

## Sletning

Et dyr, en vaccine eller en arts-/racepost må ikke slettes, hvis andre data
refererer til posten. Backend returnerer `409 Conflict`, indtil relationerne er
fjernet.

## Adoption

Slutdatoen skal ligge efter startdatoen. Prisen kan være `null`, men den må
ikke være negativ.

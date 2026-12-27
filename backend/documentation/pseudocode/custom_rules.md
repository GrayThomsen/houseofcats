# Særlige forretningsregler

## Artspecifikke dyr

```text
VALIDER fælles dyredata med DTO
HENT art gennem fk_race_id
AFVIS underfelter, hvis de ikke passer til arten
VALIDER det komplette artspecifikke feltsæt

START transaktion
  SLET tidligere artsdata ved opdatering
  GEM dyret
  GEM artsdata
GEM transaktionen
```

## Vacciner

```text
TJEK om vaccinens art passer til dyrets art
AFVIS hvis de ikke passer
OPRET relation mellem sundhedsbesøg og vaccine
RETURNER 409 hvis relationen allerede findes
```

## Sletning

```text
FORSØG at slette posten
HVIS databasen melder en fremmednøglefejl
  RETURNER 409
ELLERS returner resultatet
```

## Adoption

```text
VALIDER datoer, ID'er og pris
TJEK at slutdato er senere end startdato
AFVIS negativ pris
GEM adoption, hvis alle regler er opfyldt
```

## Kunde og sortliste

```text
VALIDER kunde og indlejret adresse
OPRET adresse
OPRET kunde med adressens ID

VED sortliste:
  VALIDER kunde-ID og begrundelse
  OPRET sortlistepost eller returner konflikt ved dublet
```

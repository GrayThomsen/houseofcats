# Eksamensopgaven

# Projektbeskrivelse

Der skal bygges en webapplikation med frontend, backend og database. Selve
applikationen er der stor frihed i forhold til, men der er faste krav til,
hvilke teknologier der må og skal anvendes. Projektet udarbejdes i grupper af
to eller tre personer, der alle har ansvar for hele applikationen.

Det forventes at projektetarbejdet holder ferie mellem jul og nytår, selv om afleveringen først ligger efter nytår.

## Aflevering

Aflevering d. 07.01.2027

Opgaven må <ins>**IKKE**</ins> arbejdes på efter denne frist.

Projektet afleveres som ét dokument med link til GitHub-repositoriet.

## Datoer

- d. 8 december 2026: Sidste frist for gruppedannelse.
- d. 7 januar 2027: Afleveringsfrist for projekt.
- d. 13 - 15 januar 2027: Afvikling af mundtlig eksamen. 

# Opgavebeskrivelse

Vi skal bygge en CRUD-applikation med et webinterface til at oprette, læse,
opdatere og slette data. Temaet er valgfrit, men må ikke være et
kursushåndteringssystem til Hogwarts School of Witchcraft & Wizardry.

## Minimumskrav

Databasen skal have mindst fire større tabeller ud over koblingstabeller. Den
skal også bruge én-til-mange-, mange-til-én- og mange-til-mange-relationer.

Der skal være regler ud over databasens egne begrænsninger. Det kan fx være, at
en låner højst kan have en bog i 30 dage, eller at en kunde kun kan leje otte
film ad gangen. Reglerne vælger gruppen selv.

Vi skal have testdata for mere end 50 elementer af hver type – så længe det giver mening. En biograf har næppe mere end 50 sale, men der er mere end 50 sæder i hver sal, og mere end 50 kunder der har købt billet! Og data skal være realistiske, ikke noget med kunde1, kunde2, kunde3, og så videre…

Systemet skal kunne håndtere at to eller flere frontends kører samtidig og snakker med backenden!

### Tjekliste

- [ ] Alle typer relationer i databasen.
- [ ] Mere end fire større tabeller ud over koblingstabeller.
- [ ] Backendregler adskilt fra normalisering og databasebegrænsninger.
- [ ] Større data indhold (mere end 50 af hver type (hvor det giver mening)).
- [ ] Data skal virke "Realistisk".

## Begrænsinger

Vi skal ikke designe login eller andre funktioner baseret på en brugers
adgangsoplysninger.

Der må ikke være tjenester, som kører i baggrunden. Al handling skal ske gennem
interaktion i frontenden.

## Teknologier

Frontend: **React**

Backend: **Node.js & Express.js**

*Der må kun benyttes JavaScript i de ovenstående, ikke TypeScript*.

Database: **PostgreSQL**

Vi <ins>**SKAL**</ins> skrive SQL, dette må ikke abstraheres væk med ORMs eller andre lignende teknologier.

## Lokal drift

Frontend, backend og database skal kunne installeres og køres lokalt på samme
maskine. Der må ikke bruges online hosting.

## GitHub

GitHub skal bruges <ins>**AKTIVT**</ins>, både til udvikling og aflevering.

Vi må kun bruge ét repository som alle har adgang til.

### Krav til repository

Repositoriet <ins>**SKAL**</ins> indeholde disse mapper:

- [ ] `api-test` (Bruno-filer)
- [ ] `backend` (repository → service → controller → route → app)
- [ ] `database` (SQL-filer med sikkerhedskopier af data)
- [ ] `docs` (pseudokode og dokumentation)
- [ ] frontend (React)

> *"I bestemmer selv jeres commit- og branchstrategi, men det forventes, at I
> arbejder professionelt med Git og GitHub, og at jeres commit-historik
> efterfølgende afspejler, hvordan I har arbejdet."*
>
> *- Peter Lind*

## Kunstig intelligens

### Projektet

Kunstig intelligens må bruges som sparringspartner, til forslag, automatisk
fuldførelse og som støtte til arbejdsprocessen.

Det må ikke bruges til at "løse" noget af opgaven for os, da det kan medføre bortvisning.

Vi er alle 100% ansvarlige for <ins>**ALT**</ins> hvad vi afleverer.

### Dokumentation

Kunstig intelligens må ikke bruges til at skrive vores dokumentation. Den skal
være kort, præcis og hurtig at læse og give et overblik over arbejdet.

Dokumentationen skal ikke have overdreven opsætning eller mange emojier.

### Eksamen

Under eksamen er det ikke tilladt at bruge A.I. (Husk at slå det fra)

## Dokumentation

Vi skal ikke skrive en rapport.

GitHub-repositoriet skal have en letlæselig `README.md`, som dokumenterer
projektet.



> *"Filen må gerne prioritere det overordnede indhold, og så linke til yderligere detaljer i docs mappen."*
> *-Peter Lind*

### Dokumentationsoversigt

- Overordnet oversigt
  - Liste over alle gruppemedlemmer – med fulde navn og github brugernavn
  - Projektets navn og en meget kort beskrivelse af projekttypen (såsom bookingsystem)
  - Screenshots af den kørende frontend
  - Lidt længere beskrivelse af projektets formål og anvendelse (såsom brugerscenarier)
- Frontend
  - Beskrivelse af hvordan man kan få en lokal udgave af frontenden til at udvikle på - connecte den til backenden, og få den op at køre
  - Oversigt over komponenter - komponenthierarki
  - Skitser af alle sider og komponenter
- Backend
  - Beskrivelse af hvordan man kan få en lokal udgave af backenden til at udvikle på - connecte den til databasen, og få den op at køre.
    - Herunder beskrivelse af indholdet i `.env`-filen
  - Overordnet arkitekturbeskrivelse, mappestruktur, navngivning og
    ressourceoversigt
  - Pseudokode for særlige servicefunktioner
  - API-beskrivelse med alle endpoints, metoder og ruter
- Database
  - Beskrivelse af hvordan man kan få en lokal udgave af databasen til at udvikle på
  - Komplet E/R-diagram (med angivelse af keys, datatyper og størrelser på alle felter i alle tabeller)

Dokumentationen skal være læsbar på GitHub og lokalt uden ekstra programmer
eller onlinetjenester.

> *"Skriv så lidt og så kortfattet som muligt – fjern eventuelle standard-genererede README-filer, og undlad at generere lange forklarende tekster. Målgruppen er udviklere på jeres eget niveau, men uden kendskab til projektet, som meget hurtigt skal kunne onboardes, så de kan foretage ændringer eller fejlrettelser i koden. Skriv derfor lige præcis dét de har behov for at vide!"*
> *-Peter Lind*

## Eksaminationen

Eksamen er individuel. Det vil sige at vi alle står alene under eksaminationen.

Alle i gruppen skal:

- [ ] Have projektet kørende lokalt
- [ ] Have deres egen del af projektet at fremvise (ca. 5 min)

De efterfølgende 15-20 minutter bruges på spørgsmål til projektet og almen pensum. Oversigten er her: [Link til begreber, termer og eksamensemner](https://petlatkea.notion.site/Begreber-termer-og-eksamensemner-40e1d7fec097806ead18df0c3ca45f2b).

Det forventes vi kan <ins>**ALT**</ins> nævnt i dokumentet.

Som nævnt tidligere: Ingen A.I. anvendes under eksamen. Sørg for at have slået alt fra.

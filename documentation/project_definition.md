# Eksamensopgaven (Beskrevet)

# Projektbeskrivelse

Der skal bygges en fullstack webapplikation med frontend, backend og database. Selve applikationen er der stor frihed i forhold til, men der er faste krav til hvilke teknologier der må og skal anvendes. Projektet skal udarbejdes i grupper af 2 eller 3 personer, der alle har det fulde ansvar for hele applikationen. I må arbejde lige så meget på projektet som I ønsker frem til afleveringen – der er ikke afsat fast tid i undervisningen til projektarbejdet, andet end til mulighed for at opsøge vejledning.

Det forventes at projektetarbejdet holder ferie mellem jul og nytår, selv om afleveringen først ligger efter nytår.

## Aflevering

Aflevering d. 07.01.2027

Opgaven må <ins>**IKKE**</ins> arbejdes på efter denne frist.

Projektet afleveres som ét dokument med link til GitHub repository.

## Datoer

- d. 8 december 2026: Sidste frist for gruppedannelse.
- d. 7 januar 2027: Afleveringsfrist for projekt.
- d. 13 - 15 januar 2027: Afvikling af mundtlig eksamen. 

# Opgavebeskrivelse

Vi skal bygge en CRUD (Create, Read, Update, Delete) applikation med et webinterface. Temaet er valgfrit, dog må man ikke lave et *Course Management System til Hogwarts School of Witchcraft & Wizardry.*

## Minimumskrav

Uanset hvad vi vælger skal vi have en applikation med en database der har mindst fire større tabeller (udover junction tabeller), og både benytter one-to-many, many-to-one, og many-to-many relationer. 

Der skal være nogle ”regler” udover hvad databasens egne constraints sætter op – for eksempel at en låner ikke kan have en bog i mere end 30 dage, at man ikke kan leje mere en otte film på samme tid, eller noget helt tredje. Disse regler skal vi selv finde på.

Vi skal have testdata for mere end 50 elementer af hver type – så længe det giver mening. En biograf har næppe mere end 50 sale, men der er mere end 50 sæder i hver sal, og mere end 50 kunder der har købt billet! Og data skal være realistiske, ikke noget med kunde1, kunde2, kunde3, og så videre…

Systemet skal kunne håndtere at to eller flere frontends kører samtidig og snakker med backenden!

### Checklist

- [ ] Alle typer relationer i database (one-to-one, one-to-many & many-to-many).
- [ ] Mere end 4 større tabeller (foruden junction tables).
- [ ] Backend "regler", seperat fra almindelig normalisering og database constraints.
- [ ] Større data indhold (mere end 50 af hver type (hvor det giver mening)).
- [ ] Data skal virke "Realistisk".

## Begrænsinger

Vi skal ikke designe login eller andre funktioner, baseret på en brugers "credentials".

Der skal ikke være "services" der kører i baggrunden. Al handling bør ske, ved interaktion i frontenden.

## Teknologier

Frontend: **React**

Backend: **Node.js & Express.js**

*Der må kun benyttes JavaScript i de ovenstående, ikke TypeScript*.

Database: **PostgreSQL**

Vi <ins>**SKAL**</ins> skrive SQL, dette må ikke abstraheres væk med ORMs eller andre lignende teknologier.

## Deployment

Alle 3 dele (frontend, backend og database) skal kunne installeres og køres lokalt på den samme maskine. Man må ikke bruge online hosting.

## GitHub

GitHub skal bruges <ins>**AKTIVT**</ins>, både til udvikling og aflevering.

Vi må kun bruge ét repository som alle har adgang til.

### Repository Checklist (krav)

Repositoriet <ins>**SKAL**</ins> indeholde disse mapper:

- [ ] api-test (Bruno filer)
- [ ] backend (Repository → Service → Controller → Route → app)
- [ ] database (.sql filer med back-ups af Data)
- [ ] docs (Pseudo og dokumentation)
- [ ] frontend (React)

> *"I bestemmer selv jeres commit og branching-strategi, men det forventes at I arbejder professionelt med brug af git og GitHub, og at jeres commit-historik efterfølgende vil afspejle hvordan I har arbejdet."* 
> *- Peter Lind*

## Artificiel Intelligence

### Projektet

A.I. må bruges som sparingskammerat, "ghost suggestions", autocompletion og generelt som en støtte til arbejdsprocessen.

Det må ikke bruges til at "løse" noget af opgaven for os, da det kan medføre bortvisning.

Vi er alle 100% ansvarlige for <ins>**ALT**</ins> hvad vi afleverer.

### Dokumentation

Vi skal ikke bruge A.I. til at skrive vores docs. Idéen er at den skal være kort, koncis og hurtig at læse. Den er til at give et overblik over vores arbejde og ikke for at være terminologisk præcis.

Peter efterspørger at der ikke er fancy opsætning, eller emojis over det hele 👌

### Eksamen

Under eksamen er det ikke tilladt at bruge A.I. (Husk at slå det fra)

## Dokumentation

Vi skal ikke skrive en rapport.

I vores GitHub repository, skal der dog være en letlæselig "README.md" (.md står for Markdown). Denne fil skal være dokumenterende for projektet. 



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
  - Wireframes over alle sider / komponenter
- Backend
  - Beskrivelse af hvordan man kan få en lokal udgave af backenden til at udvikle på - connecte den til databasen, og få den op at køre.
    - Herunder, beskrivelse af hvad .env filen skal indeholde
  - Overordnet arkitekturbeskrivelse, mappestruktur, navngivning, ressource-oversigt
  - Pseudokode el. lign. for service-funktioner - ikke standard CRUD-operationer, men dem der er særlige i applikationen
  - API-beskrivelse - oversigt over alle endpoints med method og route
- Database
  - Beskrivelse af hvordan man kan få en lokal udgave af databasen til at udvikle på
  - Komplet E/R-diagram (med angivelse af keys, datatyper og størrelser på alle felter i alle tabeller)

Dokumentationen skal være læsbar både online på GitHub og lokalt. Det må ikke kræve at man bruger yderligere programmer (såsom Figma) eller online services.

> *"Skriv så lidt og så kortfattet som muligt – fjern eventuelle standard-genererede README-filer, og undlad at generere lange forklarende tekster. Målgruppen er udviklere på jeres eget niveau, men uden kendskab til projektet, som meget hurtigt skal kunne onboardes, så de kan foretage ændringer eller fejlrettelser i koden. Skriv derfor lige præcis dét de har behov for at vide!"*
> *-Peter Lind*

# Eksaminationen

Eksamen er individuel. Det vil sige at vi alle står alene under eksaminationen.

Alle i gruppen skal:

- [ ] Have projektet kørende lokalt
- [ ] Have deres egen del af projektet at fremvise (ca. 5 min)

De efterfølgende 15-20 minutter bruges på spørgsmål til projektet og almen pensum. Oversigten er her: [Link til begreber, termer og eksamensemner](https://petlatkea.notion.site/Begreber-termer-og-eksamensemner-40e1d7fec097806ead18df0c3ca45f2b).

Det forventes vi kan <ins>**ALT**</ins> nævnt i dokumentet.

Som nævnt tidligere: Ingen A.I. anvendes under eksamen. Sørg for at have slået alt fra.

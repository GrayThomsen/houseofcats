# House of Cats

Administrationssystem til et dyreinternat. Medarbejdere kan administrere dyr,
kunder, lokationer, adoptioner og sundhedsbesøg.

## Gruppemedlemmer

- Emil Gray Thomsen [@GrayThomsen](https://github.com/GrayThomsen)
- Sarah Timann Olsen [@sarahtimann](https://github.com/sarahtimann)
- Penny Vera Weber Kristiansen [@PennyVera](https://github.com/pennyvera)

## Teknologier

- Frontend: React, React Router, Vite og Tailwind CSS
- Backend: Node.js og Express
- Database: PostgreSQL
- Validering: Zod

## Kom i gang

Installer alle afhængigheder fra projektets rodmappe:

```bash
npm run full-install
```

Opret en `.env` i [`backend/`](./backend) som beskrevet i
[databaseopsætningen](./database/documentation/credentials.md), og importér
derefter databasedumpet [`The_Whole_Shabang.sql`](./database/migrations/The_Whole_Shabang.sql).

Start frontend og backend samlet:

```bash
npm run system
```

Frontend køres normalt på `http://localhost:5173`, og backend på
`http://localhost:3000`.

## GitHub

Projektets kode og dokumentation ligger i repositoryet
[GrayThomsen/houseofcats](https://github.com/GrayThomsen/houseofcats).

Udviklingen foregår med Git og GitHub:

- Ændringer laves i branches og samles gennem pull requests.
- Kodeændringer gennemgås, før de flettes til hovedbranchen.
- Issues bruges til at beskrive opgaver og fejl.
- Commits skal være små og have en tydelig dansk beskrivelse.
- Hemmelige værdier, især `backend/.env`, må ikke committes.

## Filstruktur

```text
houseofcats/
├── backend/
│   ├── api/             # En mappe pr. API-ressource
│   ├── dto/             # Zod-skemaer til request-validering
│   ├── documentation/   # Arkitektur, API og pseudokode
│   ├── errors/          # Global fejlbehandling
│   ├── houseofcats_api/ # Bruno-forespørgsler
│   └── server.js        # Express-opstart
├── database/
│   ├── documentation/   # Databaseopsætning og struktur
│   └── migrations/      # SQL-schema og data
├── documentation/       # Projektdefinition, kontrakt og referencer
├── frontend/
│   ├── documentation/   # Frontend-pseudokode
│   ├── public/          # Statiske filer
│   └── src/             # Sider, komponenter, layout og routing
└── package.json         # Kommandoer til samlet installation og start
```

Hver backendressource følger flowet `router → controller → service →
repository`. Databasetilgang ligger derfor i repositories, mens validering og
HTTP-håndtering ligger i controllere og DTO'er.

## Dokumentation

- [`backend/`](./backend) – API, DTO'er, services og repositories.
  - [Backenddesign](./backend/documentation/design/design.md)
  - [API-beskrivelse](./backend/documentation/pseudocode/api.md)
  - [Backend-pseudokode og forretningsregler](./backend/documentation/pseudocode/custom_rules.md)
  - [Zod-reference](./backend/dto/zod-reference.md)
- [`documentation/`](./documentation) – projektbeskrivelse og samarbejde.
  - [Projektdefinition](./documentation/project_definition.md)
  - [Projektdokumentation](./documentation/project_documentation.md)
  - [Gruppekontrakt](./documentation/group_contract.md)
  - [Referencer](./documentation/references.md)
- [`frontend/`](./frontend) – React-applikation.
  - [Frontend README](./frontend/README.md)
  - [Pseudokode](./frontend/documentation/pseudo.md)
- [`database/`](./database) – PostgreSQL-migrationer og testdata.
  - [Databasestruktur](./database/documentation/structure.md)
  - [Design](./database/documentation/design/design.md)
  - [Lokal databaseopsætning](./database/documentation/credentials.md)

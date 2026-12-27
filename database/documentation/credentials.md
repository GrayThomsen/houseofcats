# Lokal databaseopsætning

Backend forbinder til PostgreSQL gennem følgende miljøvariabler:

```env
DB_HOST=localhost
DB_PORT=5432
DB_USER=<lokal_databasebruger>
DB_PASSWORD=<lokal_adgangskode>
DB_NAME=houseofcats
```

Læg værdierne i `backend/.env`. Filen må ikke indtastes i Git.

Opret databasen og en bruger med rettigheder til den. Importér derefter
`database/migrations/The_Whole_Shabang.sql` med `psql`, pgAdmin eller DataGrip.

Start backend efter import:

```bash
npm run start --prefix backend
```

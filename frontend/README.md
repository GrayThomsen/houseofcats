# Frontend

Frontend er en React-applikation bygget med Vite, React Router og Tailwind CSS.

## Lokal udvikling

Backend forventes at køre på `http://localhost:3000`.

```bash
npm install
npm run dev
```

Vite starter normalt frontenden på `http://localhost:5173`.

## Kommandoer

- `npm run dev` starter udviklingsserveren.
- `npm run build` bygger produktionsversionen.
- `npm run lint` kontrollerer JavaScript og JSX.

## Routing

React Router bruger `Layout.jsx` som hovedrute. Layoutets `<Outlet />`
indsætter den aktive side mellem header og footer. Ruten `*` viser 404-siden.

## Dyresiden

`/dyreinternat` henter dyr fra backendens `/rescues`-endpoint. Søgeteksten
sendes som `search`, mens `page` og `page_size` styrer pagineringen.

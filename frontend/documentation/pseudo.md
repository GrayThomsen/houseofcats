# Frontend-pseudokode

## Dyr og pagination

```text
side = 1
søgning = ""

når side eller søgning ændres:
  opret URL-parametre page, page_size og search
  hent /rescues med parametrene
  hvis kaldet lykkes:
    gem dyr og pagineringsdata
  ellers:
    vis fejlbesked

når brugeren søger:
  gem søgeteksten
  nulstil side til 1

når brugeren vælger næste side:
  øg siden med 1, hvis en næste side findes
```

## Routing

`BrowserRouter` læser URL'en. Hovedrouten viser layoutet, og `<Outlet />`
renderer den aktive side. Hvis ingen rute matcher, vises wildcard-siden med
status 404.
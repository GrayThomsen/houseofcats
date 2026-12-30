import { useEffect, useState } from "react";
import LocationsList from "../components/LocationsList.jsx";

const API_URL = "http://localhost:3000/locations"; // Backendens endpoint for at hente lokationer

export default function LocationsPage() {
  const [locations, setLocations] = useState([]); // Starter som en tom liste, som senere fyldes med lokationer hentet fra API'et
  const [error, setError] = useState(""); // Starter som en tom streng, som senere kan indeholde fejlmeddelelser
  const [loading, setLoading] = useState(true); // Starter som true, hvilket indikerer, at dataene er ved at blive hentet

  useEffect(() => {
    // Sender HTTP GET-request til API'et for at hente lokationer, når komponenten mountes (første gang den vises i browseren)
    fetch(API_URL)
      .then((response) => {
        if (!response.ok) {
          // Kontrollerer om HTTP-responsen er ok 200. Hvis ikke, fejl med statuskoden nedenfor.
          throw new Error(`HTTP-fejl: ${response.status}`);
        }
        return response.json(); // Vellykket respons, konverterer JSON-data til JavaScript-objekt
      })
      .then(setLocations) // Opdaterer state med de hentede lokationer, så de kan vises i komponenten og browseren
      .catch((err) => setError(err.message)) // Hvis der opstår en fejl under fetch, gemmes fejlmeddelelsen i state, så den kan vises i browseren
      .finally(() => setLoading(false)); // Uanset om fetch lykkes eller fejler, sættes loading til false, hvilket indikerer, at dataene er hentet (eller fejlet) og komponenten kan opdateres i browseren
  }, []); // Tomt array depedency: kun én gang, når siden åbnes, fetches lokationer fra API'et

  return (
    <section>
      <h1>Lokationer</h1>
      {loading && <p>Henter lokationer...</p>}
      {error && <p>Fejl: {error}</p>}
      {!loading && !error && <LocationsList locations={locations} />}
      {/* LocationsPage sender listen videre til LocationsList som prop med navnet locations */}
    </section>
  );
}

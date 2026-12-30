import { useEffect, useState } from "react";
import CustomersList from "../components/CustomersList.jsx";
import CreateCustomerModal from "../components/CreateCustomerModal.jsx";
import UpdateCustomerModal from "../components/UpdateCustomerModal.jsx";

// Til test af ConfirmationPopup.jsx
// import { useState } from "react";
// import ConfirmationPopup from "../components/ConfirmationPopup.jsx";

// import Button from "../components/Button.jsx";

const API_URL = "http://localhost:3000/customers"; // Backendens endpoint for at hente kunder

export default function CustomersPage() {
  const [customers, setCustomers] = useState([]); // Starter som en tom liste, som senere fyldes med kunder hentet fra API'et
  const [error, setError] = useState(""); // Starter som en tom streng, som senere kan indeholde fejlmeddelelser
  const [loading, setLoading] = useState(true); // Starter som true, hvilket indikerer, at dataene er ved at blive hentet
  const [searchTerm, setSearchTerm] = useState(""); // Søgefunktion, som starter tom og opdateres, når brugeren skriver i søgefeltet
  const [deleteError, setDeleteError] = useState(""); // Sletning af kunder: Starter som en tom streng
  const [createModalOpen, setCreateModalOpen] = useState(false);
  const [refreshKey, setRefreshKey] = useState(0);
  const [customerToEdit, setCustomerToEdit] = useState(null);

  useEffect(() => {
    // Sender HTTP GET-request til API'et for at hente kunder, når komponenten mountes (første gang den vises i browseren)
    fetch(API_URL)
      .then((response) => {
        if (!response.ok) {
          // Kontrollerer om HTTP-responsen er ok 200. Hvis ikke, fejl med statuskoden nedenfor.
          throw new Error(`HTTP-fejl: ${response.status}`);
        }
        return response.json(); // Vellykket respons, konverterer JSON-data til JavaScript-objekt
      })
      .then(setCustomers) // Opdaterer state med de hentede kunder, så de kan vises i komponenten og browseren
      .catch((err) => setError(err.message)) // Hvis der opstår en fejl under fetch, gemmes fejlmeddelelsen i state, så den kan vises i browseren
      .finally(() => setLoading(false)); // Uanset om fetch lykkes eller fejler, sættes loading til false, hvilket indikerer, at dataene er hentet (eller fejlet) og komponenten kan opdateres i browseren
  }, [refreshKey]); // Tomt array depedency: kun én gang, når siden åbnes, fetches kunder fra API'et

  async function handleDeleteCustomer(id) {
    setDeleteError("");

    try {
      const response = await fetch(`${API_URL}/${id}`, {
        method: "DELETE",
      });

      if (!response.ok) {
        const result = await response.json();
        throw new Error(result.message || "Kunden kunne ikke slettes.");
      }

      setCustomers((currentCustomers) =>
        currentCustomers.filter((customer) => customer.id !== id),
      );
    } catch (error) {
      setDeleteError(error.message);
    }
  }

  const normalizedSearch = searchTerm.trim().toLowerCase();

  const filteredCustomers = customers.filter((customer) =>
    `${customer.first_name} ${customer.last_name}`
      .toLowerCase()
      .includes(normalizedSearch),
  );

  return (
    <section>
      <div className="mb-6">
        <h1>Kunder</h1>

        <div className="mt-4 flex flex-col gap-4 md:flex-row md:items-end">
          <label htmlFor="customer-search" className="block flex-1">
            Søg på for- eller efternavn
            <input
              id="customer-search"
              type="search"
              value={searchTerm}
              onChange={(event) => setSearchTerm(event.target.value)}
              placeholder="Søg efter en kunde..."
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2 focus:border-sky-600 focus:outline-none focus:ring-2 focus:ring-sky-200"
            />
          </label>
        </div>
        <button
          type="button"
          onClick={() => setCreateModalOpen(true)}
          className="rounded-lg border border-black bg-black px-4 py-2 text-white"
        >
          Opret ny kunde
        </button>

        <CreateCustomerModal
          open={createModalOpen}
          onClose={() => setCreateModalOpen(false)}
          onCreated={() => setRefreshKey((current) => current + 1)}
        />
      </div>
      {loading && <p>Henter kunder...</p>}
      {error && <p>Fejl: {error}</p>}

      {!loading && !error && customers.length === 0 && (
        <p>Der er ingen kunder at vise.</p>
      )}

      {!loading &&
        !error &&
        customers.length > 0 &&
        filteredCustomers.length === 0 && (
          <p>Ingen kunder matcher søgningen.</p>
        )}

      {deleteError && <p role="alert">Fejl ved sletning: {deleteError}</p>}

      {!loading && !error && filteredCustomers.length > 0 && (
        <CustomersList
          customers={filteredCustomers}
          onDelete={handleDeleteCustomer}
          onEdit={setCustomerToEdit}
        />
      )}
      <UpdateCustomerModal
        open={customerToEdit !== null}
        customer={customerToEdit}
        onClose={() => setCustomerToEdit(null)}
        onUpdated={() => {
          setCustomerToEdit(null);
          setRefreshKey((current) => current + 1);
        }}
      />
      {/* CustomersPage sender listen videre til CustomersList som prop med navnet customers */}
    </section>
  );
}

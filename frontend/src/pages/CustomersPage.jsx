import {useEffect, useState} from "react";
import CustomersList from "../CustomersList.jsx";
import CreateCustomerModal from "../CreateCustomerModal.jsx";
import UpdateCustomerModal from "../UpdateCustomerModal.jsx";
import SearchBar from "../SearchBar.jsx";
import { useSearchParams } from "react-router";

// Til test af ConfirmationPopup.jsx
// import { useState } from "react";
// import ConfirmationPopup from "../components/ConfirmationPopup.jsx";

// import Button from "../components/Button.jsx";

const API_URL = "http://localhost:3000/customers"; // Backendens endpoint for at hente kunder

export default function CustomersPage() {
  const [customers, setCustomers] = useState([]); // Starter som en tom liste, som senere fyldes med kunder hentet fra API'et
  const [error, setError] = useState(""); // Starter som en tom streng, som senere kan indeholde fejlmeddelelser
  const [loading, setLoading] = useState(true); // Starter som true, hvilket indikerer, at dataene er ved at blive hentet
  // const [searchTerm, setSearchTerm] = useState(""); // Søgefunktion, som starter tom og opdateres, når brugeren skriver i søgefeltet
  const [deleteError, setDeleteError] = useState(""); // Sletning af kunder: Starter som en tom streng
  const [createModalOpen, setCreateModalOpen] = useState(false);
  const [refreshKey, setRefreshKey] = useState(0);
  const [customerToEdit, setCustomerToEdit] = useState(null);

  const [searchParams, setSearchParams] = useSearchParams();
  const [pagination, setPagination] = useState(null);

  const pageSize = 9;
  const requestedPage = Number(searchParams.get("page"));
  const page = Number.isInteger(requestedPage) && requestedPage > 0 ? requestedPage : 1;
  const search = searchParams.get("search")?.trim() ?? "";

  const changePage = (nextPage) => {
    const nextParams = new URLSearchParams(searchParams);
    nextParams.set("page", String(nextPage));
    setSearchParams(nextParams);
  };

  const handleSearch = (query) => {
    const nextParams = new URLSearchParams(searchParams);

    if (query) {
      nextParams.set("search", query);
    } else {
      nextParams.delete("search");
    }

    nextParams.set("page", "1");
    setSearchParams(nextParams);
  };

  useEffect(() => {
    const controller = new AbortController();

    const loadCustomers = async () => {
      setLoading(true);
      setError("");

      try {
        const query = new URLSearchParams({
          page: String(page),
          page_size: String(pageSize),
        });

        if (search) query.set("search", search);

        const response = await fetch(`${API_URL}?${query.toString()}`, {
          signal: controller.signal,
        });

        if (!response.ok) {
          throw new Error(`HTTP-fejl: ${response.status}`);
        }

        const data = await response.json();
        setCustomers(data.customers);
        setPagination(data.pagination);
      } catch (requestError) {
        if (requestError.name !== "AbortError") {
          setError(requestError.message);
        }
      } finally {
        if (!controller.signal.aborted) {
          setLoading(false);
        }
      }
    };

    loadCustomers();
    return () => controller.abort();
  }, [page, pageSize, search, refreshKey]);

  async function handleDeleteCustomer(id) {
    setDeleteError("");

    try {
      const response = await fetch(`${API_URL}/${id}`, { method: "DELETE" });

      if (!response.ok) {
        const result = await response.json().catch(() => null);
        throw new Error(result?.message || "Kunden kunne ikke slettes.");
      }

      setRefreshKey((current) => current + 1);
    } catch (requestError) {
      setDeleteError(requestError.message);
    }
  }

  return (
    <section>
      <div className="mb-6">
        <h1>Kunder</h1>

        <SearchBar
          key={search}
          initialSearch={search}
          onSearch={handleSearch}
          label="Søg på navn, e-mail eller telefonnummer"
          placeholder="Søg efter navn, e-mail eller telefonnummer..."
        />

        <button type="button" onClick={() => setCreateModalOpen(true)} className="rounded-lg border border-black bg-black px-4 py-2 text-white">
          Opret ny kunde
        </button>

        <CreateCustomerModal
          open={createModalOpen}
          onClose={() => setCreateModalOpen(false)}
          onCreated={() => {
            setRefreshKey((current) => current + 1);
            changePage(1);
          }}
        />
      </div>
      {loading && <p>Henter kunder...</p>}
      {error && <p>Fejl: {error}</p>}

      {deleteError && <p role="alert">Fejl ved sletning: {deleteError}</p>}

      {!loading && !error && customers.length === 0 && (
        <p>{search.trim() ? `Ingen kunder matcher "${search.trim()}".` : "Der er ingen kunder at vise."}</p>
      )}

      {!loading && !error && customers.length > 0 && (
        <CustomersList customers={customers} onDelete={handleDeleteCustomer} onEdit={setCustomerToEdit} />
      )}
      {pagination && pagination.totalPages > 1 && (
        <nav aria-label="Sidenavigation" className="mt-6 flex items-center justify-center gap-4">
          <button
            type="button"
            onClick={() => changePage(page - 1)}
            disabled={loading || page === 1}
            className="rounded-lg border border-black bg-white px-4 py-2 disabled:opacity-40">
            Forrige
          </button>

          <span>
            Side {pagination.page} af {pagination.totalPages}
          </span>

          <button
            type="button"
            onClick={() => changePage(page + 1)}
            disabled={loading || page >= pagination.totalPages}
            className="rounded-lg border border-black bg-black px-4 py-2 text-white disabled:opacity-40">
            Næste
          </button>
        </nav>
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

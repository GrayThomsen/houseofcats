import { useEffect, useState } from "react";
import StaffsList from "../components/StaffsList.jsx";
import CreateStaffModal from "../components/CreateStaffModal.jsx";
import UpdateStaffModal from "../components/UpdateStaffModal.jsx";
import SearchBar from "../components/SearchBar.jsx";
import { useSearchParams } from "react-router";

const API_URL = "http://localhost:3000/staff";

export default function StaffsPage() {
  const [staff, setStaff] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [deleteError, setDeleteError] = useState("");
  // const [searchTerm, setSearchTerm] = useState("");
  const [createModalOpen, setCreateModalOpen] = useState(false);
  const [refreshKey, setRefreshKey] = useState(0);
  const [staffToEdit, setStaffToEdit] = useState(null);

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

    if (query) nextParams.set("search", query);
    else nextParams.delete("search");

    nextParams.set("page", "1");
    setSearchParams(nextParams);
  };

  useEffect(() => {
    const controller = new AbortController();

    const loadStaff = async () => {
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
        setStaff(data.staff);
        setPagination(data.pagination);
      } catch (requestError) {
        if (requestError.name !== "AbortError") {
          setError(requestError.message);
        }
      } finally {
        if (!controller.signal.aborted) setLoading(false);
      }
    };

    loadStaff();
    return () => controller.abort();
  }, [page, search, refreshKey]);

  async function handleDeleteStaff(id) {
    setDeleteError("");

    try {
      const response = await fetch(`${API_URL}/${id}`, {
        method: "DELETE",
      });

      if (!response.ok) {
        const result = await response.json();
        throw new Error(result.message || "Medarbejderen kunne ikke slettes.");
      }

      setRefreshKey((current) => current + 1);
    } catch (err) {
      setDeleteError(err.message);
    }
  }

  return (
    <section>
      <div className="mb-6">
        <h1>Medarbejdere</h1>

        <SearchBar
          key={search}
          initialSearch={search}
          onSearch={handleSearch}
          label="Søg på navn, rolle eller lokation"
          placeholder="Søg efter navn, rolle eller lokation..."
        />

        <button type="button" onClick={() => setCreateModalOpen(true)} className="rounded-lg border border-black bg-black px-4 py-2 text-white">
          Opret ny medarbejder
        </button>

        <CreateStaffModal
          open={createModalOpen}
          onClose={() => setCreateModalOpen(false)}
          onCreated={() => setRefreshKey((current) => current + 1)}
          changePage={1}
        />
      </div>

      {loading && <p>Henter medarbejdere...</p>}
      {error && <p role="alert">Fejl: {error}</p>}
      {deleteError && <p role="alert">Fejl ved sletning: {deleteError}</p>}

      {!loading && !error && staff.length === 0 && <p>{search ? `Ingen medarbejdere matcher "${search}".` : "Der er ingen medarbejdere at vise."}</p>}

      {!loading && !error && staff.length > 0 && <StaffsList staff={staff} onDelete={handleDeleteStaff} onEdit={setStaffToEdit} />}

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

      <UpdateStaffModal
        open={staffToEdit !== null}
        staff={staffToEdit}
        onClose={() => setStaffToEdit(null)}
        onUpdated={() => {
          setStaffToEdit(null);
          setRefreshKey((current) => current + 1);
        }}
      />
    </section>
  );
}

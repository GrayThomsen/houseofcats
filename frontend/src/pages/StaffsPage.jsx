import { useEffect, useState } from "react";
import StaffsList from "../components/StaffsList.jsx";
import CreateStaffModal from "../components/CreateStaffModal.jsx";
import UpdateStaffModal from "../components/UpdateStaffModal.jsx";

const API_URL = "http://localhost:3000/staff";

export default function StaffsPage() {
  const [staff, setStaff] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [deleteError, setDeleteError] = useState("");
  const [searchTerm, setSearchTerm] = useState("");
  const [createModalOpen, setCreateModalOpen] = useState(false);
  const [refreshKey, setRefreshKey] = useState(0);
  const [staffToEdit, setStaffToEdit] = useState(null);

  const normalizedSearch = searchTerm.trim().toLowerCase();

  const filteredStaff = staff.filter((person) =>
    [person.first_name, person.last_name, person.email, person.role_title, person.location_name]
      .filter(Boolean)
      .join(" ")
      .toLowerCase()
      .includes(normalizedSearch),
  );

  useEffect(() => {
    setLoading(true);
    setError("");

    fetch(API_URL)
      .then(async (response) => {
        const data = await response.json();

        if (!response.ok) {
          throw new Error(data.message || `HTTP-fejl: ${response.status}`);
        }

        return data;
      })
      .then(setStaff)
      .catch((err) => setError(err.message))
      .finally(() => setLoading(false));
  }, [refreshKey]);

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

      setStaff((currentStaff) => currentStaff.filter((person) => person.id !== id));
    } catch (err) {
      setDeleteError(err.message);
    }
  }

  return (
    <section>
      <h1>Medarbejdere</h1>

      <div className="mb-6 flex items-center justify-between gap-4">
        <label htmlFor="staff-search" className="block flex-1">
          Søg på navn, e-mail, rolle eller lokation
          <input
            id="staff-search"
            type="search"
            value={searchTerm}
            onChange={(event) => setSearchTerm(event.target.value)}
            placeholder="Søg efter en medarbejder..."
            className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
          />
        </label>

        <button type="button" onClick={() => setCreateModalOpen(true)} className="rounded-lg border border-black bg-black px-4 py-2 text-white">
          Opret ny medarbejder
        </button>
      </div>

      {loading && <p>Henter medarbejdere...</p>}
      {error && <p role="alert">Fejl: {error}</p>}
      {deleteError && <p role="alert">Fejl ved sletning: {deleteError}</p>}

      {!loading && !error && filteredStaff.length === 0 && staff.length > 0 && <p>Ingen medarbejdere matcher søgningen.</p>}

      {!loading && !error && (filteredStaff.length > 0 || staff.length === 0) && (
        <StaffsList staff={filteredStaff} onDelete={handleDeleteStaff} onEdit={setStaffToEdit} />
      )}
      <CreateStaffModal open={createModalOpen} onClose={() => setCreateModalOpen(false)} onCreated={() => setRefreshKey((current) => current + 1)} />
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

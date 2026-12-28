import { useEffect, useState } from "react";
import Button from "../Button.jsx";
import StaffsList from "../StaffsList.jsx";

const API_URL = "http://localhost:3000/staff";

export default function StaffsPage() {
  const [staff, setStaff] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [deleteError, setDeleteError] = useState("");

  useEffect(() => {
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
  }, []);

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
      <div className="mb-6 flex items-center justify-between">
        <h1>Medarbejdere</h1>
        <Button to="/medarbejdere/ny">Opret ny medarbejder</Button>
      </div>

      {loading && <p>Henter medarbejdere...</p>}
      {error && <p role="alert">Fejl: {error}</p>}
      {deleteError && <p role="alert">Fejl ved sletning: {deleteError}</p>}

      {!loading && !error && <StaffsList staff={staff} onDelete={handleDeleteStaff} />}
    </section>
  );
}

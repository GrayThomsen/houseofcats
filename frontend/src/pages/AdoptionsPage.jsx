import { useEffect, useState } from "react";
import AdoptionInformationModal from "../components/AdoptionInformationModal.jsx";
const ADOPTIONS_URL = "http://localhost:3000/adoptions";
const STATUSES_URL = "http://localhost:3000/statuses";

let pendingAdoptionsRequest;

function fetchAdoptions() {
  if (!pendingAdoptionsRequest) {
    pendingAdoptionsRequest = fetch(ADOPTIONS_URL)
      .then((response) => {
        if (!response.ok) {
          throw new Error(`Kunne ikke hente adoptioner (HTTP ${response.status}).`);
        }
        return response.json();
      })
      .then((data) => {
        if (!Array.isArray(data)) {
          throw new Error("API'et returnerede et ugyldigt adoptionssvar.");
        }
        return data;
      })
      .finally(() => {
        pendingAdoptionsRequest = null;
      });
  }

  return pendingAdoptionsRequest;
}
function fetchStatuses() {
  return fetch(STATUSES_URL)
    .then((response) => {
      if (!response.ok) {
        throw new Error(`Kunne ikke hente statusser (HTTP ${response.status}).`);
      }
      return response.json();
    })
    .then((data) => {
      if (!Array.isArray(data)) {
        throw new Error("API'et returnerede et ugyldigt statusssvar.");
      }
      return data;
    });
}

const statusStyles = {
  Aktiv: "bg-green-100 text-green-800",
  Afsluttet: "bg-slate-100 text-slate-700",
};

const dateFormatter = (date) => {
  return new Date(date).toLocaleDateString("da-DK", { timeZone: "CET" });
};

function AdoptionsPage() {
  const [adoptions, setAdoptions] = useState([]);
  const [statuses, setStatuses] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  useEffect(() => {
    let cancelled = false;

    Promise.all([fetchAdoptions(), fetchStatuses()])
      .then(([adoptionData, statusData]) => {
        if (!cancelled) {
          setAdoptions(adoptionData);
          setStatuses(statusData);
        }
      })
      .catch((fetchError) => {
        if (!cancelled) {
          setError(fetchError instanceof Error ? fetchError.message : "Kunne ikke hente adoptioner.");
        }
      })
      .finally(() => {
        if (!cancelled) {
          setLoading(false);
        }
      });

    return () => {
      cancelled = true;
    };
  }, []);
  const [createModalOpen, setCreateModalOpen] = useState(false);

  return (
    <section>
      <AdoptionInformationModal open={createModalOpen} onClose={() => setCreateModalOpen(false)} onCreated={() => setRefreshKey((current) => current + 1)} />

      <div className="flex items-center justify-between">
        <h1>Adoptioner</h1>
        <a href="adoptioner/registrer" className="blackButton">
          Opret ny adoption
        </a>
      </div>
      {/* INSERT REAL SEARCHBAR WHENEVER EMIL IS FINISHED */}
      <div className="mb-6 flex items-center  gap-4">
        <input type="text" placeholder="Søg efter dyr" className="inputField" />
        <button type="button" className="blackButton">
          søg
        </button>
      </div>

      <select className="inputField" name="filter" id="filter">
        <option value="all">Alle</option>
        {statuses.map((status) => {
          return (
            <option key={status.id} value={status.id}>
              {status.title}
            </option>
          );
        })}
      </select>

      {loading && <p>Henter adoptioner...</p>}
      {error && <p role="alert">Fejl: {error}</p>}
      {!loading && !error && adoptions.length === 0 && <p>Der er ingen adoptioner at vise.</p>}
      {!loading && !error && adoptions.length > 0 && (
        <ul className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
          {adoptions.map((adoption) => {
            return <AdoptionCard key={adoption.adoption_id} adoption={adoption} onClick={() => setCreateModalOpen(true)} />;
          })}
        </ul>
      )}
    </section>
  );
}

export default AdoptionsPage;

const AdoptionCard = ({ adoption, onClick }) => {
  const status = adoption.end_date === null ? "Aktiv" : "Afsluttet";

  return (
    <li className="container cursor-pointer" onClick={onClick}>
      <div className="flex items-start justify-between gap-3">
        <h3 className="">{adoption.rescue_name}</h3>
        <span className={`rounded-(--radius-small) px-3 py-1  ${statusStyles[status]}`}>{status}</span>
      </div>
      <dl className="mt-4 grid grid-cols-2 gap-x-4 gap-y-3 text-sm">
        <div>
          <dt className="text-slate-500">Dyretype</dt>
          <dd className="font-medium text-slate-900">{adoption.rescue_species}</dd>
        </div>
        <div>
          <dt className="text-slate-500">Adoptant</dt>
          <dd className="font-medium text-slate-900">
            {adoption.customer_first_name} {adoption.customer_last_name}
          </dd>
        </div>
        <div>
          <dt className="text-slate-500">Startdato</dt>
          <dd className="font-medium text-slate-900">{dateFormatter(adoption.start_date)}</dd>
        </div>
        {adoption.end_date && (
          <div>
            <dt className="text-slate-500">Slutdato</dt>
            <dd className="font-medium text-slate-900">{dateFormatter(adoption.end_date)}</dd>
          </div>
        )}
      </dl>
    </li>
  );
};

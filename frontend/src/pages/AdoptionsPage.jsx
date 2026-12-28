import { useEffect, useState } from "react";

const API_URL = "http://localhost:3000/adoptions";

let pendingAdoptionsRequest;

function fetchAdoptions() {
  if (!pendingAdoptionsRequest) {
    pendingAdoptionsRequest = fetch(API_URL)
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

const statusStyles = {
  Aktiv: "bg-green-100 text-green-800",
  Afsluttet: "bg-slate-100 text-slate-700",
};

function AdoptionsPage() {
  const [adoptions, setAdoptions] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  useEffect(() => {
    let cancelled = false;

    fetchAdoptions()
      .then((data) => {
        if (!cancelled) {
          setAdoptions(data);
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

  return (
    <div>
      <h1>Adoptioner</h1>
      <section className="bg-[#FBFCFD]">
        <div>
          <button className="mb-2 text-xl font-bold">Opret ny adoption</button>
        </div>

        <input type="text" placeholder="Søg efter dyr" className="self-stretch h-11 px-2.5 py-1.25 bg-white rounded-lg outline-1 outline-Color outline-slate-200 inline-flex justify-start items-center gap-2.5" />
        <button>søg</button>

        <select name="filter" id="filter">
          <option value="all">Alle</option>
          <option value="active">Aktive</option>
          <option value="inProgress">Igangværende</option>
          <option value="completed">Afsluttede</option>
        </select>

        {loading && <p>Henter adoptioner...</p>}
        {error && <p role="alert">Fejl: {error}</p>}
        {!loading && !error && adoptions.length === 0 && <p>Der er ingen adoptioner at vise.</p>}
        {!loading && !error && adoptions.length > 0 && (
          <ul className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
            {adoptions.map((adoption) => {
              const status = adoption.end_date === null ? "Aktiv" : "Afsluttet";

              return (
                <li key={adoption.adoption_id} className="rounded-2xl border border-slate-300 bg-white p-4">
                  <div className="flex items-start justify-between gap-3">
                    <h3 className="text-lg font-semibold capitalize">{adoption.rescue_name}</h3>
                    <span className={`shrink-0 rounded-full px-3 py-1 text-sm font-medium ${statusStyles[status]}`}>{status}</span>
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
                      <dd className="font-medium text-slate-900">{new Date(adoption.start_date).toLocaleDateString("da-DK", { timeZone: "UTC" })}</dd>
                    </div>
                    {adoption.end_date && (
                      <div>
                        <dt className="text-slate-500">Slutdato</dt>
                        <dd className="font-medium text-slate-900">{new Date(adoption.end_date).toLocaleDateString("da-DK", { timeZone: "UTC" })}</dd>
                      </div>
                    )}
                  </dl>
                </li>
              );
            })}
          </ul>
        )}
      </section>
    </div>
  );
}

export default AdoptionsPage;

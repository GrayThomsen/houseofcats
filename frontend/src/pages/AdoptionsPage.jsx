import { useEffect, useState } from "react";
import { useSearchParams } from "react-router";
import AdoptionInformationModal from "../components/AdoptionInformationModal.jsx";
import Pagination from "../components/Pagination.jsx";
import SearchBar from "../components/SearchBar.jsx";

const ADOPTIONS_URL = "http://localhost:3000/adoptions";
const STATUSES_URL = "http://localhost:3000/statuses";

const statusStyles = {
  registered: "bg-blue-100 text-blue-800",
  adopted: "bg-green-100 text-green-800",
  returned: "bg-slate-100 text-slate-700",
};

const dateFormatter = (date) => {
  return new Date(date).toLocaleDateString("da-DK", { timeZone: "CET" });
};

const priceFormatter = (price) => {
  if (price === null || price === undefined) return "Gratis";
  return new Intl.NumberFormat("da-DK", {
    style: "currency",
    currency: "DKK",
    maximumFractionDigits: 2,
  }).format(price);
};

function AdoptionsPage() {
  const [adoptions, setAdoptions] = useState([]);
  const [statuses, setStatuses] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [selectedAdoptionId, setSelectedAdoptionId] = useState(null);
  const [searchParams, setSearchParams] = useSearchParams();

  const search = searchParams.get("search")?.trim() ?? "";
  const statusId = searchParams.get("status_id") ?? "all";
  const requestedPage = Number(searchParams.get("page"));
  const page = Number.isInteger(requestedPage) && requestedPage > 0 ? requestedPage : 1;
  const pageSize = 18;
  const totalPages = Math.ceil(adoptions.length / pageSize);
  // The API returns the full filtered list, so pagination is applied locally.
  const paginatedAdoptions = adoptions.slice((page - 1) * pageSize, page * pageSize);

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

  const handleStatusChange = (event) => {
    const nextParams = new URLSearchParams(searchParams);
    if (event.target.value === "all") nextParams.delete("status_id");
    else nextParams.set("status_id", event.target.value);
    nextParams.set("page", "1");
    setSearchParams(nextParams);
  };

  useEffect(() => {
    const controller = new AbortController();

    const loadAdoptions = async () => {
      setLoading(true);
      setError("");

      try {
        const query = new URLSearchParams();
        if (search) query.set("search", search);
        if (statusId !== "all") query.set("status_id", statusId);

        const adoptionUrl = query.size > 0 ? `${ADOPTIONS_URL}?${query}` : ADOPTIONS_URL;
        const [adoptionResponse, statusResponse] = await Promise.all([fetch(adoptionUrl, { signal: controller.signal }), fetch(STATUSES_URL, { signal: controller.signal })]);

        if (!adoptionResponse.ok) {
          throw new Error(`Kunne ikke hente adoptioner (HTTP ${adoptionResponse.status}).`);
        }
        if (!statusResponse.ok) {
          throw new Error(`Kunne ikke hente statusser (HTTP ${statusResponse.status}).`);
        }

        const [adoptionData, statusData] = await Promise.all([adoptionResponse.json(), statusResponse.json()]);
        if (!Array.isArray(adoptionData) || !Array.isArray(statusData)) {
          throw new Error("API'et returnerede et ugyldigt svar.");
        }

        setAdoptions(adoptionData);
        setStatuses(statusData);
      } catch (requestError) {
        if (requestError.name !== "AbortError") {
          setError(requestError instanceof Error ? requestError.message : "Kunne ikke hente adoptioner.");
        }
      } finally {
        if (!controller.signal.aborted) {
          setLoading(false);
        }
      }
    };

    loadAdoptions();
    return () => controller.abort();
  }, [search, statusId]);

  return (
    <section>
      <AdoptionInformationModal open={selectedAdoptionId !== null} adoptionId={selectedAdoptionId} onClose={() => setSelectedAdoptionId(null)} />

      <div className="flex mb-6 items-center justify-between">
        <div>
          <h1>Adoptioner</h1>
          <p className="text-slate-600">Oversigt over aktuelle og tideligere adoptioner.</p>
        </div>
        <a href="adoptioner/registrer" className="blackButton">
          Opret ny adoption
        </a>
      </div>
      <div
        className="
      mb-3 md:mb-0 md:flex md:items-start md:justify-between
      "
      >
        <SearchBar key={search} initialSearch={search} onSearch={handleSearch} label="Søg efter dyr, dyrets id eller adoptant" placeholder="Søg efter dyr, dyrets id eller adoptant" />

        <div>
          <button type="button" className="whiteButton" disabled={statusId === "all"} onClick={() => handleStatusChange({ target: { value: "all" } })}>
            Alle
          </button>
          <select className=" rounded-lg border border-slate-300  bg-white px-3 py-2 text-sm sm:max-w-md h-fit" name="filter" id="filter" value={statusId} onChange={handleStatusChange}>
            <option value="all">Alle</option>
            {statuses.map((status) => {
              return (
                <option className="" key={status.id} value={status.id}>
                  {status.title}
                </option>
              );
            })}
          </select>
        </div>
      </div>

      {loading && <p>Henter adoptioner...</p>}
      {error && <p role="alert">Fejl: {error}</p>}
      {!loading && !error && adoptions.length === 0 && <p>Der er ingen adoptioner at vise.</p>}
      {!loading && !error && adoptions.length > 0 && (
        <div aria-busy={loading}>
          <ul className="grid gap-4 sm:grid-cols-2 xl:grid-cols-3">
            {paginatedAdoptions.map((adoption) => {
              return <AdoptionCard key={adoption.adoption_id} adoption={adoption} onClick={() => setSelectedAdoptionId(adoption.adoption_id)} />;
            })}
          </ul>

          <Pagination page={page} totalPages={totalPages} onPageChange={changePage} loading={loading} />
        </div>
      )}
    </section>
  );
}

// hent
export default AdoptionsPage;

const AdoptionCard = ({ adoption, onClick }) => {
  return (
    <li className="container cursor-pointer" onClick={onClick}>
      <div className="flex items-start justify-between gap-3">
        <h2 className="">{adoption.rescue_name}</h2>
        <span className={`rounded-(--radius-small) px-3 py-1 capitalize ${statusStyles[adoption.status] ?? "bg-slate-100 text-slate-700"}`}>{adoption.status}</span>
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
        <div>
          <dt className="text-slate-500">Betalt pris</dt>
          <dd className="font-medium text-slate-900">{priceFormatter(adoption.paid_price)}</dd>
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

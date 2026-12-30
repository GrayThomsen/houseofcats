import {useEffect, useState} from "react";
import {useNavigate, useSearchParams} from "react-router";
import Pagination from "../components/Pagination.jsx";
import SearchBar from "../components/SearchBar.jsx";
import CreateRescueModal from "../components/RescueModal.jsx";

// For searches
const searchConfig = {
  fields: ["name", "species", "race"],
  label: "Søg efter navn, dyreart eller race",
  placeholder: "Søg efter navn, dyreart eller race",
};

const formatArrivalDate = (date) => {
  if (!date) return "Ikke angivet";

  const [year, month, day] = date.slice(0, 10).split("-");
  return year && month && day ? `${day}/${month}/${year}` : "Ikke angivet";
};

export default function RescueCentrePage() {
  const [rescues, setRescues] = useState([]);
  const navigate = useNavigate();
  const [searchParams, setSearchParams] = useSearchParams();
  const [pagination, setPagination] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [deleteError, setDeleteError] = useState("");
  const [createModalOpen, setCreateModalOpen] = useState(false);
  const [refreshKey, setRefreshKey] = useState(0);
  const [showAllRescues, setShowAllRescues] = useState(false);
  //? I reccomend a value in the 3-times table for better grid layout.
  const pageSize = 9;
  const requestedPage = Number(searchParams.get("page"));
  const page =
    Number.isInteger(requestedPage) && requestedPage > 0 ? requestedPage : 1;
  const totalPages = pagination?.totalPages ?? 1;

  const deleteRescue = async (selectedRescueId) => {
    setDeleteError("");
    try {
      const response = await fetch(
        `http://localhost:3000/rescues/${selectedRescueId}`,
        {
          method: "DELETE",
        },
      );
      if (!response.ok) {
        if (response.status === 409) {
          throw new Error(
            "Dyret kan ikke slettes, fordi det er tilknyttet andre oplysninger, f.eks. adoptioner eller helbredsbesøg.",
          );
        }
        throw new Error(`Dyret kunne ikke slettes (HTTP ${response.status}).`);
      }
      setRefreshKey((prev) => prev + 1);
    } catch (error) {
      setDeleteError(error.message);
    }
  };

  // Change the current page in the URL search parameters
  const changePage = (nextPage) => {
    const nextParams = new URLSearchParams(searchParams);
    nextParams.set("page", String(nextPage));
    setSearchParams(nextParams);
  };

  // Get the current search query from the URL parameters
  const search = searchParams.get("search")?.trim() ?? "";

  const handleSearch = (query) => {
    const nextParams = new URLSearchParams();
    if (query) nextParams.set("search", query);
    nextParams.set("page", "1");
    setSearchParams(nextParams);
  };

  const openRescue = (rescue) => {
    navigate(`/dyreinternat/${rescue.id}`);
  };

  const closeRescueModal = () => {
    setCreateModalOpen(false);
  };

  useEffect(() => {
    const controller = new AbortController();

    const loadRescues = async () => {
      setLoading(true);
      setError("");

      try {
        const query = new URLSearchParams({
          page: String(page),
          page_size: String(pageSize),
          search_fields: searchConfig.fields.join(","),
          include_adopted: String(showAllRescues),
        });
        if (search) query.set("search", search);

        const response = await fetch(
          `http://localhost:3000/rescues?${query.toString()}`,
          {signal: controller.signal},
        );

        if (!response.ok) {
          throw new Error(
            `Dyrene kunne ikke hentes (HTTP ${response.status}).`,
          );
        }

        const data = await response.json();

        const lastPage = Math.max(data.pagination.totalPages, 1);
        if (page > lastPage) {
          const nextParams = new URLSearchParams(searchParams);
          nextParams.set("page", String(lastPage));
          setSearchParams(nextParams, {replace: true});
          return;
        }

        setRescues(data.rescues);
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

    loadRescues();
    return () => controller.abort();
  }, [
    page,
    search,
    refreshKey,
    showAllRescues,
    searchParams,
    setSearchParams,
  ]);

  return (
    <section aria-labelledby="rescue-centre-title">
      <div className="mb-6 flex items-start justify-between gap-4">
        <div>
          <h1 id="rescue-centre-title">Dyr</h1>
          <p className="text-slate-600">
            Oversigt over dyrene på dyreinternatet.
          </p>
        </div>
        <button
          type="button"
          aria-label="Opret nyt dyr"
          onClick={() => setCreateModalOpen(true)}
          className="rounded-lg border border-black bg-black px-4 py-2 text-white"
        >
          Opret dyr
        </button>
      </div>

      <SearchBar
        key={search}
        initialSearch={search}
        onSearch={handleSearch}
        label={searchConfig.label}
        placeholder={searchConfig.placeholder}
      />

      <label className="mb-4 flex w-fit items-center gap-2">
        <input
          type="checkbox"
          checked={showAllRescues}
          onChange={(event) => {
            setShowAllRescues(event.target.checked);
            const nextParams = new URLSearchParams(searchParams);
            nextParams.set("page", "1");
            setSearchParams(nextParams);
          }}
        />
        Vis også adopterede dyr
      </label>

      {loading && rescues.length === 0 && (
        <p role="status" aria-label="Henter dyr">
          Henter dyr...
        </p>
      )}
      {error && (
        <p
          role="alert"
          aria-label="Fejl ved hentning af dyr"
          className="text-red-700"
        >
          Fejl: {error}
        </p>
      )}
      {deleteError && (
        <p
          role="alert"
          aria-label="Fejl ved sletning af dyr"
          className="text-red-700"
        >
          {deleteError}
        </p>
      )}

      {!loading && !error && rescues.length === 0 && (
        <p>
          {search
            ? `Ingen dyr matcher "${search}".`
            : "Der er ingen dyr at vise."}
        </p>
      )}

      {!error && rescues.length > 0 && (
        <div aria-busy={loading}>
          <ul
            aria-label="Dyr på dyreinternatet"
            className="grid grid-cols-1 gap-4 md:grid-cols-2 lg:grid-cols-3"
          >
            {rescues.map((rescue) => (
              <li
                key={rescue.id}
                role="button"
                tabIndex="0"
                aria-label={`Åbn oplysninger om ${rescue.name}`}
                onClick={() => openRescue(rescue)}
                onKeyDown={(event) => {
                  if (
                    event.target === event.currentTarget &&
                    (event.key === "Enter" || event.key === " ")
                  ) {
                    event.preventDefault();
                    openRescue(rescue);
                  }
                }}
                className="cursor-pointer rounded-2xl border border-slate-300 bg-white p-5 transition hover:border-slate-500 hover:shadow-sm focus:outline-none focus:ring-2 focus:ring-black"
              >
                <div className="mb-4 flex items-start justify-between gap-3">
                  <h2>{rescue.name}</h2>
                  <span className="rounded bg-yellow-200 px-3 py-1 text-xs">
                    {rescue.species}
                  </span>
                  <button
                    type="button"
                    aria-label={`Slet ${rescue.name}`}
                    onClick={(event) => {
                      event.stopPropagation();
                      deleteRescue(rescue.id);
                    }}
                    className="rounded-lg border border-black bg-black px-4 py-2 text-white"
                  >
                    Slet dyr
                  </button>
                </div>

                <dl className="space-y-2 text-sm">
                  <div className="flex justify-between gap-4">
                    <dt className="text-slate-600">Race</dt>
                    <dd className="text-right">{rescue.race}</dd>
                  </div>
                  <div className="flex justify-between gap-4">
                    <dt className="text-slate-600">Køn</dt>
                    <dd>{rescue.sex}</dd>
                  </div>
                  <div className="flex justify-between gap-4">
                    <dt className="text-slate-600">Lokation</dt>
                    <dd className="text-right">
                      {rescue.location || "Ikke angivet"}
                    </dd>
                  </div>
                  <div className="flex justify-between gap-4">
                    <dt className="text-slate-600">Ankomstdato</dt>
                    <dd>
                      <time dateTime={rescue.arrival_date?.slice(0, 10)}>
                        {formatArrivalDate(rescue.arrival_date)}
                      </time>
                    </dd>
                  </div>
                </dl>
              </li>
            ))}
          </ul>

          {pagination && (
            <Pagination
              page={page}
              totalPages={totalPages}
              onPageChange={changePage}
              loading={loading}
            />
          )}
        </div>
      )}

      <CreateRescueModal
        open={createModalOpen}
        onClose={closeRescueModal}
        onSaved={() => {
          setRefreshKey((current) => current + 1);
          const nextParams = new URLSearchParams(searchParams);
          nextParams.set("page", "1");
          setSearchParams(nextParams);
        }}
      />
    </section>
  );
}

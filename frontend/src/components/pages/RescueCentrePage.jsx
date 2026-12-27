import {useEffect, useState} from "react";
import {useSearchParams} from "react-router";
import RescueSearch from "../RescueSearch.jsx";
import CreateRescueModal from "../CreateRescueModal.jsx";

const formatArrivalDate = (date) => {
  if (!date) return "Ikke angivet";

  const [year, month, day] = date.slice(0, 10).split("-");
  return year && month && day ? `${day}.${month}.${year}` : "Ikke angivet";
};

export default function RescueCentrePage() {
  const [rescues, setRescues] = useState([]);
  const [searchParams, setSearchParams] = useSearchParams();
  const [pagination, setPagination] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [createModalOpen, setCreateModalOpen] = useState(false);
  const [refreshKey, setRefreshKey] = useState(0);
  //? I reccomend a value in the 3-times table for better grid layout.
  const pageSize = 9;
  const requestedPage = Number(searchParams.get("page"));
  const page =
    Number.isInteger(requestedPage) && requestedPage > 0 ? requestedPage : 1;
  const search = searchParams.get("search")?.trim() ?? "";

  useEffect(() => {
    const controller = new AbortController();

    const loadRescues = async () => {
      setLoading(true);
      setError("");

      try {
        const query = new URLSearchParams({
          page: String(page),
          page_size: String(pageSize),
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
  }, [page, search, refreshKey]);

  const handleSearch = (query) => {
    const nextParams = new URLSearchParams();
    if (query) nextParams.set("search", query);
    nextParams.set("page", "1");
    setSearchParams(nextParams);
  };

  const changePage = (nextPage) => {
    const nextParams = new URLSearchParams(searchParams);
    nextParams.set("page", String(nextPage));
    setSearchParams(nextParams);
  };

  return (
    <section>
      <div className="mb-6 flex items-start justify-between gap-4">
        <div>
          <h1>Dyr</h1>
          <p className="text-[var(--slate)]">
            Oversigt over dyrene på dyreinternatet.
          </p>
        </div>
        <button
          type="button"
          onClick={() => setCreateModalOpen(true)}
          className="rounded-lg border border-black bg-black px-4 py-2 text-white"
        >
          Opret dyr
        </button>
      </div>

      <RescueSearch
        key={search}
        initialSearch={search}
        onSearch={handleSearch}
      />

      {loading && rescues.length === 0 && <p>Henter dyr...</p>}
      {error && <p className="text-red-700">Fejl: {error}</p>}

      {!loading && !error && rescues.length === 0 && (
        <p>
          {search
            ? `Ingen dyr matcher "${search}".`
            : "Der er ingen dyr at vise."}
        </p>
      )}

      {!error && rescues.length > 0 && (
        <div aria-busy={loading}>
          <ul className="grid grid-cols-1 gap-4 md:grid-cols-2 lg:grid-cols-3">
            {rescues.map((rescue) => (
              <li
                key={rescue.id}
                className="rounded-2xl border border-slate-300 bg-[var(--offwhite)] p-5"
              >
                <div className="mb-4 flex items-start justify-between gap-3">
                  <h2>{rescue.name}</h2>
                  <span className="rounded bg-[var(--yellow)] px-3 py-1 text-xs">
                    {rescue.species}
                  </span>
                </div>

                <dl className="space-y-2 text-sm">
                  <div className="flex justify-between gap-4">
                    <dt className="text-[var(--slate)]">Race</dt>
                    <dd className="text-right">{rescue.race}</dd>
                  </div>
                  <div className="flex justify-between gap-4">
                    <dt className="text-[var(--slate)]">Køn</dt>
                    <dd>{rescue.sex}</dd>
                  </div>
                  <div className="flex justify-between gap-4">
                    <dt className="text-[var(--slate)]">Lokation</dt>
                    <dd className="text-right">
                      {rescue.location || "Ikke angivet"}
                    </dd>
                  </div>
                  <div className="flex justify-between gap-4">
                    <dt className="text-[var(--slate)]">Ankomstdato</dt>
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

          {pagination && pagination.totalPages > 1 && (
            <nav
              aria-label="Sidenavigation"
              className="mt-6 flex items-center justify-center gap-4"
            >
              <button
                type="button"
                onClick={() => changePage(page - 1)}
                disabled={loading || page === 1}
                className="rounded-lg border border-black bg-white px-4 py-2 disabled:cursor-not-allowed disabled:opacity-40"
              >
                Forrige
              </button>
              <span className="text-sm">
                Side {pagination.page} af {pagination.totalPages}
              </span>
              <button
                type="button"
                onClick={() => changePage(page + 1)}
                disabled={loading || page >= pagination.totalPages}
                className="rounded-lg border border-black bg-black px-4 py-2 text-white disabled:cursor-not-allowed disabled:opacity-40"
              >
                Næste
              </button>
            </nav>
          )}
        </div>
      )}

      <CreateRescueModal
        open={createModalOpen}
        onClose={() => setCreateModalOpen(false)}
        onCreated={() => {
          setRefreshKey((current) => current + 1);
          const nextParams = new URLSearchParams(searchParams);
          nextParams.set("page", "1");
          setSearchParams(nextParams);
        }}
      />
    </section>
  );
}

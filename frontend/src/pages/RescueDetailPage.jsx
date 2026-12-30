import {useEffect, useState} from "react";
import {Link, useParams} from "react-router";
import CreateHealthVisitModal from "../components/CreateHealthVisitModal.jsx";
import RescueModal from "../components/RescueModal.jsx";

const formatDate = (date) => {
  if (!date) return "Ikke angivet";
  const [year, month, day] = date.slice(0, 10).split("-");
  return year && month && day ? `${day}.${month}.${year}` : "Ikke angivet";
};

const formatBoolean = (value) => {
  if (value === null || value === undefined) return "Ukendt";
  return value ? "Ja" : "Nej";
};

const formatPrice = (value) =>
  value === null || value === undefined ? "Ikke angivet" : `${value} kr.`;

const customerName = (adoption) =>
  [adoption.customer_first_name, adoption.customer_last_name]
    .filter(Boolean)
    .join(" ");

const address = (adoption) =>
  [
    [adoption.street, adoption.house_number].filter(Boolean).join(" "),
    [adoption.floor, adoption.door].filter(Boolean).join(", "),
    [adoption.post_code, adoption.city].filter(Boolean).join(" "),
    adoption.country,
  ]
    .filter(Boolean)
    .join(", ");

function InfoList({items}) {
  return (
    <dl className="grid grid-cols-1 gap-x-8 text-sm sm:grid-cols-2">
      {items.map(({label, value}) => (
        <div
          key={label}
          className="flex justify-between gap-4 border-b border-slate-200 py-2"
        >
          <dt className="text-slate-600">{label}</dt>
          <dd className="text-right font-medium capitalize">
            {value === "" || value === null || value === undefined
              ? "Ikke angivet"
              : value}
          </dd>
        </div>
      ))}
    </dl>
  );
}

export default function RescueDetailPage() {
  const {id} = useParams();
  const [rescue, setRescue] = useState(null);
  const [visits, setVisits] = useState([]);
  const [adoptions, setAdoptions] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [refreshKey, setRefreshKey] = useState(0);
  const [editOpen, setEditOpen] = useState(false);
  const [visitOpen, setVisitOpen] = useState(false);

  useEffect(() => {
    const controller = new AbortController();

    const loadDetails = async () => {
      setLoading(true);
      setError("");

      try {
        const [rescueResponse, visitsResponse, adoptionsResponse] =
          await Promise.all([
            fetch(`http://localhost:3000/rescues/${id}`, {
              signal: controller.signal,
            }),
            fetch(
              `http://localhost:3000/health_visits?rescue_id=${encodeURIComponent(id)}`,
              {signal: controller.signal},
            ),
            fetch(`http://localhost:3000/adoptions/${id}/history`, {
              signal: controller.signal,
            }),
          ]);

        if (!rescueResponse.ok || !visitsResponse.ok || !adoptionsResponse.ok) {
          throw new Error(
            rescueResponse.status === 404
              ? "Dyret findes ikke."
              : "Dyrets oplysninger kunne ikke hentes.",
          );
        }

        const [rescueData, visitData, adoptionData] = await Promise.all([
          rescueResponse.json(),
          visitsResponse.json(),
          adoptionsResponse.json(),
        ]);

        setRescue(rescueData);
        setVisits(
          [...visitData].sort((a, b) =>
            b.created_date.localeCompare(a.created_date),
          ),
        );
        setAdoptions(
          [...adoptionData].sort((a, b) =>
            b.start_date.localeCompare(a.start_date),
          ),
        );
      } catch (requestError) {
        if (requestError.name !== "AbortError") setError(requestError.message);
      } finally {
        if (!controller.signal.aborted) setLoading(false);
      }
    };

    loadDetails();
    return () => controller.abort();
  }, [id, refreshKey]);

  if (loading) return <p>Henter dyrets oplysninger...</p>;
  if (error)
    return (
      <p role="alert" className="text-red-700">
        Fejl: {error}
      </p>
    );
  if (!rescue) return <p>Dyret findes ikke.</p>;

  const generalInfo = [
    {label: "Dyreart", value: rescue.species},
    {label: "Race", value: rescue.race},
    {label: "Køn", value: rescue.sex},
    {label: "Farve", value: rescue.color},
    {label: "Fødselsdato", value: formatDate(rescue.birthday_date)},
    {label: "Ankomstdato", value: formatDate(rescue.arrival_date)},
    {label: "Lokation", value: rescue.location},
    {
      label: "Vægt",
      value: rescue.weight ? `${rescue.weight} kg` : "Ikke angivet",
    },
    {label: "Pris", value: formatPrice(rescue.price)},
    {label: "Steriliseret", value: formatBoolean(rescue.sterile)},
    {label: "Tam", value: formatBoolean(rescue.tame)},
    {label: "Børnevenlig", value: formatBoolean(rescue.child_friendly)},
    {label: "Kan bo med andre dyr", value: formatBoolean(rescue.other_animals)},
    {label: "Afhængig af", value: rescue.dependant_on},
  ];

  // Samler oplysninger, der kun findes for bestemte dyrearter.
  const subtypeInfo = [
    {label: "Chippet", value: rescue.chipped},
    {label: "Pelspleje", value: rescue.grooming},
    {label: "Udendørsdyr", value: rescue.outdoor},
    {label: "Aktivitetsniveau", value: rescue.activity_level},
    {label: "Boligkrav", value: rescue.living_space},
  ]
    // Felter, som ikke findes i API-svaret, springes over.
    .filter(({value}) => value !== undefined)
    // Boolean-værdier oversættes til det læsbare "Ja" eller "Nej".
    .map((item) => ({
      ...item,
      value:
        typeof item.value === "boolean"
          ? formatBoolean(item.value)
          : item.value,
    }));

  return (
    <section className="mx-auto max-w-5xl space-y-8">
      <div className="flex flex-wrap items-start justify-between gap-4">
        <div>
          <Link to="/dyreinternat" className="text-sm text-slate-600 underline">
            Tilbage til dyrecenteret
          </Link>
          <h1 className="mt-2">Information om {rescue.name}</h1>
          <p className="text-slate-600"></p>
        </div>
      </div>

      <section className="rounded-2xl border border-slate-300 bg-white p-6">
        <div className="mb-4 flex flex-wrap items-center justify-between gap-3">
          <h2>Dyreoplysninger</h2>
          <button
            type="button"
            onClick={() => setEditOpen(true)}
            className="rounded-lg border border-black bg-black px-4 py-2 text-white"
          >
            Rediger dyr
          </button>
        </div>
        <InfoList items={generalInfo} />
        {subtypeInfo.length > 0 && (
          <div className="mt-6">
            <h3 className="font-semibold">Specielle oplysninger</h3>
            <InfoList items={subtypeInfo} />
          </div>
        )}
        <div className="mt-6 border-t border-slate-200 pt-4">
          <h3 className="font-semibold">Noter</h3>
          <p className="mt-2 whitespace-pre-wrap text-sm">
            {rescue.notes || "Ingen noter."}
          </p>
        </div>
      </section>

      <section className="rounded-2xl border border-slate-300 bg-white p-6">
        <div className="mb-4 flex flex-wrap items-center justify-between gap-3">
          <div>
            <h2>Sundhedsjournal</h2>
            <p className="text-slate-600">
              Helbredsbesøg og observationer for {rescue.name}.
            </p>
          </div>
          <button
            type="button"
            onClick={() => setVisitOpen(true)}
            className="rounded-lg border border-black bg-black px-4 py-2 text-white"
          >
            Opret journalnotat
          </button>
        </div>

        {visits.length === 0 ? (
          <p className="text-slate-600">Der er ingen journalnotater endnu.</p>
        ) : (
          <div className="grid grid-cols-1 gap-4">
            {visits.map((visit) => (
              <article key={visit.id} className="rounded-xl bg-slate-50 p-4">
                <div className="flex items-start justify-between gap-4">
                  <h3 className="font-semibold">{visit.title}</h3>
                  <time className="shrink-0 text-sm text-slate-600">
                    {formatDate(visit.created_date)}
                  </time>
                </div>
                <p className="mt-3 whitespace-pre-wrap text-sm">
                  {visit.note || "Ingen note."}
                </p>
              </article>
            ))}
          </div>
        )}
      </section>

      <section className="rounded-2xl border border-slate-300 bg-white p-6">
        <h2 className="mb-4">Adoptionshistorik</h2>
        {adoptions.length === 0 ? (
          <p className="text-slate-600">Der er ingen adoptionshistorik.</p>
        ) : (
          <div className="space-y-4">
            {adoptions.map((adoption) => (
              <article
                key={adoption.adoption_id}
                className="grid grid-cols-1 gap-4 rounded-xl bg-slate-50 p-4 md:grid-cols-2"
              >
                <div>
                  <h3 className="font-semibold">
                    {customerName(adoption) || "Ukendt adoptant"}
                  </h3>
                  <p className="mt-1 text-sm">
                    {formatDate(adoption.start_date)} –{" "}
                    {adoption.end_date
                      ? formatDate(adoption.end_date)
                      : "Aktiv adoption"}
                  </p>
                  <p className="mt-1 text-sm">
                    Status: {adoption.status || "Ikke angivet"}
                  </p>
                  <p className="mt-1 text-sm">
                    Betalt: {formatPrice(adoption.paid_price)}
                  </p>
                </div>
                <div className="text-sm">
                  <p>{adoption.customer_email || "E-mail ikke angivet"}</p>
                  <p>
                    {adoption.customer_phone_number || "Telefon ikke angivet"}
                  </p>
                  <p className="mt-2">{address(adoption)}</p>
                </div>
              </article>
            ))}
          </div>
        )}
      </section>

      <RescueModal
        open={editOpen}
        rescue={rescue}
        onClose={() => setEditOpen(false)}
        onSaved={() => setRefreshKey((current) => current + 1)}
      />
      <CreateHealthVisitModal
        open={visitOpen}
        rescueId={id}
        onClose={() => setVisitOpen(false)}
        onCreated={() => setRefreshKey((current) => current + 1)}
      />
    </section>
  );
}

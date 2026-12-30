import { useEffect, useRef, useState } from "react";

const formatDate = (date) => {
  if (!date) return "Ikke angivet";
  return new Date(date).toLocaleDateString("da-DK", { timeZone: "CET" });
};

const statusColors = {
  returneret: "text-red-700",
  registreret: "text-blue-700",
  adopteret: "text-green-700",
};

export default function AdoptionInformationModal({ open, adoptionId, onClose }) {
  const dialogRef = useRef(null);
  const [result, setResult] = useState(null);

  useEffect(() => {
    const dialog = dialogRef.current;
    if (!dialog) return;

    if (open && !dialog.open) dialog.showModal();
    if (!open && dialog.open) dialog.close();
  }, [open]);

  useEffect(() => {
    if (!open || adoptionId === null) return;

    const controller = new AbortController();

    const loadAdoption = async () => {
      try {
        const response = await fetch(`http://localhost:3000/adoptions/${encodeURIComponent(adoptionId)}`, { signal: controller.signal });

        if (!response.ok) {
          throw new Error(`Kunne ikke hente adoptionen (HTTP ${response.status}).`);
        }

        const data = await response.json();
        if (!Array.isArray(data)) {
          throw new Error("API'et returnerede ugyldige adoptionsoplysninger.");
        }
        if (data.length === 0) {
          throw new Error("Adoptionen blev ikke fundet.");
        }

        setResult({ adoptionId, adoption: data[0], error: "" });
      } catch (requestError) {
        if (requestError.name !== "AbortError") {
          setResult({
            adoptionId,
            adoption: null,
            error: requestError instanceof Error ? requestError.message : "Kunne ikke hente adoptionen.",
          });
        }
      }
    };

    loadAdoption();
    return () => controller.abort();
  }, [open, adoptionId]);

  const currentResult = result?.adoptionId === adoptionId ? result : null;
  const adoption = currentResult?.adoption;
  const address = adoption ? [[adoption.street, adoption.house_number].filter(Boolean).join(" "), [adoption.floor, adoption.door].filter(Boolean).join(", "), [adoption.post_code, adoption.city].filter(Boolean).join(" "), adoption.country].filter(Boolean).join(", ") : "";

  return (
    <dialog
      ref={dialogRef}
      aria-labelledby="adoption-information-title"
      onCancel={(event) => {
        event.preventDefault();
        onClose();
      }}
      className="m-auto max-h-[calc(100vh-2rem)] w-[calc(100%-2rem)] max-w-3xl overflow-y-auto rounded-(--radius-large) p-6 shadow-xl backdrop:bg-black/50"
    >
      <div className="flex items-center justify-between gap-4">
        <h2 id="adoption-information-title">Adoptionsoplysninger</h2>
        <button type="button" aria-label="Luk" onClick={onClose} className="px-2 py-1 text-lg">
          <span className="material-symbols-outlined" aria-hidden="true">
            Close
          </span>
        </button>
      </div>
      {!currentResult && <p className="mt-4">Henter adoptionsoplysninger...</p>}
      {currentResult?.error && (
        <p role="alert" className="mt-4 text-red-700">
          Fejl: {currentResult.error}
        </p>
      )}
      {adoption && (
        <dl className="mt-4 grid grid-cols-1 gap-x-8 sm:grid-cols-2">
          <div className="divider py-2">
            <dt className="text-slate-600">Adoptions-ID</dt>
            <dd className="font-medium">{adoption.adoption_id}</dd>
          </div>
          <div className="divider py-2">
            <dt className="text-slate-600">Status</dt>
            <dd className={`font-medium capitalize ${statusColors[adoption.status?.toLowerCase()] ?? ""}`}>{adoption.status}</dd>
          </div>
          <div className="divider py-2">
            <dt className="text-slate-600">Betalt pris</dt>
            <dd className="font-medium">
              {adoption.paid_price === null || adoption.paid_price === undefined
                ? "Gratis"
                : new Intl.NumberFormat("da-DK", {
                    style: "currency",
                    currency: "DKK",
                    maximumFractionDigits: 2,
                  }).format(adoption.paid_price)}
            </dd>
          </div>
          <div className="divider py-2">
            <dt className="text-slate-600">Dyr</dt>
            <dd className="font-medium">
              {adoption.rescue_name} ({adoption.rescue_species}, {adoption.rescue_race})
            </dd>
          </div>
          <div className="divider py-2">
            <dt className="text-slate-600">Adoptant</dt>
            <dd className="font-medium">
              {adoption.customer_first_name} {adoption.customer_last_name}
            </dd>
          </div>
          <div className="divider py-2">
            <dt className="text-slate-600">E-mail</dt>
            <dd className="font-medium">{adoption.customer_email || "Ikke angivet"}</dd>
          </div>
          <div className="divider py-2">
            <dt className="text-slate-600">Telefon</dt>
            <dd className="font-medium">{adoption.customer_phone_number || "Ikke angivet"}</dd>
          </div>
          <div className="divider py-2">
            <dt className="text-slate-600">Startdato</dt>
            <dd className="font-medium">{formatDate(adoption.start_date)}</dd>
          </div>
          <div className="divider py-2">
            <dt className="text-slate-600">Slutdato</dt>
            <dd className="font-medium">{formatDate(adoption.end_date)}</dd>
          </div>
          <div className="divider py-2 sm:col-span-2">
            <dt className="text-slate-600">Adresse</dt>
            <dd className="font-medium">{address || "Ikke angivet"}</dd>
          </div>
        </dl>
      )}
    </dialog>
  );
}

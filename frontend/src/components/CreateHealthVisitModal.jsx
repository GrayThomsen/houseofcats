import {useEffect, useRef, useState} from "react";
import {useForm} from "react-hook-form";

const today = () => {
  const date = new Date();
  const offset = date.getTimezoneOffset() * 60000;
  return new Date(date.getTime() - offset).toISOString().slice(0, 10);
};

export default function CreateHealthVisitModal({
  open,
  rescueId,
  onClose,
  onCreated,
}) {
  const dialogRef = useRef(null);
  const [submitError, setSubmitError] = useState("");
  const {
    register,
    handleSubmit,
    reset,
    formState: {errors, isSubmitting},
  } = useForm({
    defaultValues: {created_date: today()},
  });

  useEffect(() => {
    const dialog = dialogRef.current;
    if (!dialog) return;

    if (open && !dialog.open) dialog.showModal();
    if (!open && dialog.open) dialog.close();
  }, [open]);

  const closeModal = () => {
    reset({created_date: today()});
    setSubmitError("");
    onClose();
  };

  const submitVisit = async (data) => {
    setSubmitError("");

    try {
      const response = await fetch("http://localhost:3000/health_visits", {
        method: "POST",
        headers: {"Content-Type": "application/json"},
        body: JSON.stringify({
          fk_rescue_id: Number(rescueId),
          created_date: data.created_date,
          title: data.title.trim(),
          note: data.note?.trim() || null,
        }),
      });

      if (!response.ok) {
        const body = await response.json().catch(() => null);
        throw new Error(body?.message || "Journalnotatet kunne ikke oprettes.");
      }

      closeModal();
      onCreated();
    } catch (error) {
      setSubmitError(error.message);
    }
  };

  return (
    <dialog
      ref={dialogRef}
      aria-labelledby="health-visit-title"
      onCancel={(event) => {
        event.preventDefault();
        closeModal();
      }}
      className="m-auto w-[calc(100%-2rem)] max-w-lg rounded-2xl p-6 shadow-xl backdrop:bg-black/50"
    >
      <div className="mb-5 flex items-center justify-between gap-4">
        <h2 id="health-visit-title">Nyt journalnotat</h2>
        <button
          type="button"
          aria-label="Luk"
          onClick={closeModal}
          className="px-2 py-1 text-lg"
        >
          ×
        </button>
      </div>

      <form onSubmit={handleSubmit(submitVisit)} className="space-y-4">
        <label className="block text-sm">
          Dato *
          <input
            {...register("created_date", {required: "Dato er påkrævet."})}
            type="date"
            className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
          />
          {errors.created_date && (
            <span className="text-red-700">{errors.created_date.message}</span>
          )}
        </label>

        <label className="block text-sm">
          Titel *
          <input
            {...register("title", {
              required: "Titel er påkrævet.",
              maxLength: 255,
            })}
            maxLength="255"
            className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
          />
          {errors.title && (
            <span className="text-red-700">{errors.title.message}</span>
          )}
        </label>

        <label className="block text-sm">
          Note
          <textarea
            {...register("note")}
            rows="6"
            className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
          />
        </label>

        {submitError && (
          <p role="alert" className="text-red-700">
            {submitError}
          </p>
        )}

        <div className="flex justify-end gap-3">
          <button
            type="button"
            onClick={closeModal}
            className="rounded-lg border border-black bg-white px-4 py-2"
          >
            Annuller
          </button>
          <button
            type="submit"
            disabled={isSubmitting}
            className="rounded-lg border border-black bg-black px-4 py-2 text-white disabled:opacity-50"
          >
            {isSubmitting ? "Opretter..." : "Opret journalnotat"}
          </button>
        </div>
      </form>
    </dialog>
  );
}

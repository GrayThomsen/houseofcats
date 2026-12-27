import {useEffect, useRef, useState} from "react";
import {useForm} from "react-hook-form";

const today = () => {
  const date = new Date();
  const offset = date.getTimezoneOffset() * 60000;
  return new Date(date.getTime() - offset).toISOString().slice(0, 10);
};

export default function CreateRescueModal({open, onClose, onCreated}) {
  const dialogRef = useRef(null);
  const [races, setRaces] = useState([]);
  const [locations, setLocations] = useState([]);
  const [species, setSpecies] = useState([]);
  const [loadingOptions, setLoadingOptions] = useState(false);
  const [submitError, setSubmitError] = useState("");
  const {
    register,
    handleSubmit,
    reset,
    formState: {errors, isSubmitting},
  } = useForm({
    defaultValues: {
      arrival_date: today(),
      sterile: false,
      tame: false,
      child_friendly: false,
      other_animals: false,
    },
  });

  useEffect(() => {
    const dialog = dialogRef.current;
    if (!dialog) return;

    if (open && !dialog.open) dialog.showModal();
    if (!open && dialog.open) dialog.close();
  }, [open]);

  useEffect(() => {
    if (!open) return;

    const controller = new AbortController();
    const loadOptions = async () => {
      setLoadingOptions(true);
      setSubmitError("");

      try {
        const [racesResponse, speciesResponse, locationsResponse] =
          await Promise.all([
            fetch("http://localhost:3000/races", {
              signal: controller.signal,
            }),
            fetch("http://localhost:3000/species", {
              signal: controller.signal,
            }),
            fetch("http://localhost:3000/locations", {
              signal: controller.signal,
            }),
          ]);

        if (!racesResponse.ok || !speciesResponse.ok || !locationsResponse.ok) {
          throw new Error("Formularens valg kunne ikke hentes.");
        }

        const [raceData, speciesData, locationData] = await Promise.all([
          racesResponse.json(),
          speciesResponse.json(),
          locationsResponse.json(),
        ]);
        setRaces(raceData);
        setSpecies(speciesData);
        setLocations(locationData);
      } catch (error) {
        if (error.name !== "AbortError") setSubmitError(error.message);
      } finally {
        if (!controller.signal.aborted) setLoadingOptions(false);
      }
    };

    loadOptions();
    return () => controller.abort();
  }, [open]);

  const closeModal = () => {
    reset({
      arrival_date: today(),
      sterile: false,
      tame: false,
      child_friendly: false,
      other_animals: false,
    });
    setSubmitError("");
    onClose();
  };

  const submitRescue = async (data) => {
    setSubmitError("");

    const payload = {
      ...data,
      img: null,
      price: data.price === "" ? null : Number(data.price),
      weight: data.weight === "" ? null : Number(data.weight),
      birthday_date: data.birthday_date || null,
      fk_race_id: Number(data.fk_race_id),
      fk_location_id: Number(data.fk_location_id),
      fk_dependant_on_other_rescue_id: null,
      notes: data.notes?.trim() || null,
    };

    try {
      const response = await fetch("http://localhost:3000/rescues", {
        method: "POST",
        headers: {"Content-Type": "application/json"},
        body: JSON.stringify(payload),
      });
      if (!response.ok) {
        const body = await response.json().catch(() => null);
        throw new Error(body?.message || "Dyret kunne ikke oprettes.");
      }

      closeModal();
      onCreated();
    } catch (error) {
      setSubmitError(error.message);
    }
  };

  const speciesById = new Map(species.map(({id, name}) => [id, name]));

  return (
    <dialog
      ref={dialogRef}
      aria-labelledby="create-rescue-title"
      onCancel={(event) => {
        event.preventDefault();
        closeModal();
      }}
      className="m-auto max-h-[calc(100vh-2rem)] w-[calc(100%-2rem)] max-w-2xl overflow-y-auto rounded-2xl p-6 shadow-xl backdrop:bg-black/50"
    >
      <div className="mb-5 flex items-center justify-between gap-4">
        <h2 id="create-rescue-title">Opret nyt dyr</h2>
        <button
          type="button"
          aria-label="Luk"
          onClick={closeModal}
          className="px-2 py-1 text-lg"
        >
          ×
        </button>
      </div>

      <form onSubmit={handleSubmit(submitRescue)} className="space-y-5">
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <label className="block text-sm">
            Navn *
            <input
              {...register("name", {required: "Navn er påkrævet."})}
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
            {errors.name && (
              <span className="text-red-700">{errors.name.message}</span>
            )}
          </label>

          <label className="block text-sm">
            Ankomstdato *
            <input
              {...register("arrival_date", {
                required: "Ankomstdato er påkrævet.",
              })}
              type="date"
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
            {errors.arrival_date && (
              <span className="text-red-700">
                {errors.arrival_date.message}
              </span>
            )}
          </label>

          <label className="block text-sm">
            Køn *
            <select
              {...register("sex", {required: "Køn er påkrævet."})}
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            >
              <option value="">Vælg køn</option>
              <option value="Hun">Hunkøn</option>
              <option value="Han">Hankøn</option>
              <option value="Ukendt">Ukendt</option>
            </select>
            {errors.sex && (
              <span className="text-red-700">{errors.sex.message}</span>
            )}
          </label>

          <label className="block text-sm">
            Farve *
            <input
              {...register("color", {required: "Farve er påkrævet."})}
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
            {errors.color && (
              <span className="text-red-700">{errors.color.message}</span>
            )}
          </label>

          <label className="block text-sm">
            Race *
            <select
              {...register("fk_race_id", {required: "Race er påkrævet."})}
              disabled={loadingOptions}
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            >
              <option value="">Vælg race</option>
              {races.map((race) => (
                <option key={race.id} value={race.id}>
                  {race.name} ({speciesById.get(race.fk_species_id)})
                </option>
              ))}
            </select>
            {errors.fk_race_id && (
              <span className="text-red-700">{errors.fk_race_id.message}</span>
            )}
          </label>

          <label className="block text-sm">
            Lokation *
            <select
              {...register("fk_location_id", {
                required: "Lokation er påkrævet.",
              })}
              disabled={loadingOptions}
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            >
              <option value="">Vælg lokation</option>
              {locations.map((location) => (
                <option key={location.id} value={location.id}>
                  {location.name}
                </option>
              ))}
            </select>
            {errors.fk_location_id && (
              <span className="text-red-700">
                {errors.fk_location_id.message}
              </span>
            )}
          </label>

          <label className="block text-sm">
            Fødselsdato
            <input
              {...register("birthday_date")}
              type="date"
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
          </label>

          <label className="block text-sm">
            Vægt (kg)
            <input
              {...register("weight", {min: 0})}
              type="number"
              min="0"
              step="0.01"
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
          </label>

          <label className="block text-sm">
            Pris
            <input
              {...register("price", {min: 0})}
              type="number"
              min="0"
              step="0.01"
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
          </label>
        </div>

        <fieldset className="grid grid-cols-2 gap-3 sm:grid-cols-4">
          <legend className="mb-2 text-sm">Egenskaber</legend>
          <label className="flex items-center gap-2 text-sm">
            <input {...register("sterile")} type="checkbox" />
            Steriliseret
          </label>
          <label className="flex items-center gap-2 text-sm">
            <input {...register("tame")} type="checkbox" />
            Tam
          </label>
          <label className="flex items-center gap-2 text-sm">
            <input {...register("child_friendly")} type="checkbox" />
            Børnevenlig
          </label>
          <label className="flex items-center gap-2 text-sm">
            <input {...register("other_animals")} type="checkbox" />
            Andre dyr
          </label>
        </fieldset>

        <label className="block text-sm">
          Noter
          <textarea
            {...register("notes")}
            rows="3"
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
            disabled={isSubmitting || loadingOptions}
            className="rounded-lg border border-black bg-black px-4 py-2 text-white disabled:opacity-50"
          >
            {isSubmitting ? "Opretter..." : "Opret dyr"}
          </button>
        </div>
      </form>
    </dialog>
  );
}

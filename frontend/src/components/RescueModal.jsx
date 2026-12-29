import {useEffect, useRef, useState} from "react";
import {useForm, useWatch} from "react-hook-form";

const today = () => {
  const date = new Date();
  const offset = date.getTimezoneOffset() * 60000;
  return new Date(date.getTime() - offset).toISOString().slice(0, 10);
};

const subtypeDefinitions = {
  // Kun dobbelt navne da vi planlægger at ændre database til dansk.
  cat: ["chipped", "grooming", "outdoor"],
  kat: ["chipped", "grooming", "outdoor"],
  dog: ["chipped", "grooming", "activity_level", "living_space"],
  hund: ["chipped", "grooming", "activity_level", "living_space"],
  rodent: ["chipped", "grooming", "outdoor"],
  gnaver: ["chipped", "grooming", "outdoor"],
  fish: ["outdoor"],
  fisk: ["outdoor"],
  bird: ["outdoor"],
  fugl: ["outdoor"],
};

const subtypeLabels = {
  chipped: "Chippet",
  grooming: "Har brug for pelspleje",
  outdoor: "Udendørsdyr",
};

const booleanValue = (value) =>
  value === null || value === undefined ? "" : String(value);

const formValues = (rescue) => ({
  name: rescue?.name ?? "",
  arrival_date: rescue?.arrival_date?.slice(0, 10) || today(),
  sex: rescue?.sex ?? "",
  sterile: rescue?.sterile ?? false,
  price: rescue?.price ?? "",
  weight: rescue?.weight ?? "",
  color: rescue?.color ?? "",
  birthday_date: rescue?.birthday_date?.slice(0, 10) ?? "",
  tame: rescue?.tame ?? false,
  child_friendly: rescue?.child_friendly ?? false,
  other_animals: rescue?.other_animals ?? false,
  species_id: rescue?.species_id ?? "",
  fk_race_id: rescue?.fk_race_id ?? "",
  fk_location_id: rescue?.fk_location_id ?? "",
  fk_dependant_on_other_rescue_id:
    rescue?.fk_dependant_on_other_rescue_id ?? "",
  notes: rescue?.notes ?? "",
  chipped: booleanValue(rescue?.chipped),
  grooming: booleanValue(rescue?.grooming),
  outdoor: booleanValue(rescue?.outdoor),
  activity_level: rescue?.activity_level ?? "",
  living_space: rescue?.living_space ?? "",
});

const toNullableBoolean = (value) => {
  if (value === "" || value === null || value === undefined) return null;
  return value === true || value === "true";
};

export default function CreateRescueModal({
  open,
  onClose,
  onSaved,
  rescue = null,
}) {
  const dialogRef = useRef(null);
  const [races, setRaces] = useState([]);
  const [locations, setLocations] = useState([]);
  const [species, setSpecies] = useState([]);
  const [rescues, setRescues] = useState([]);
  const [loadingOptions, setLoadingOptions] = useState(false);
  const [submitError, setSubmitError] = useState("");
  const isEditing = rescue !== null;
  const {
    register,
    handleSubmit,
    reset,
    setValue,
    control,
    formState: {errors, isSubmitting},
  } = useForm({defaultValues: formValues(rescue)});

  const selectedSpeciesId = useWatch({control, name: "species_id"});
  const selectedSpecies = species.find(
    (item) => String(item.id) === String(selectedSpeciesId),
  );
  const subtypeFields =
    subtypeDefinitions[selectedSpecies?.name.toLowerCase()] ?? [];
  const availableRaces = races.filter(
    (race) => String(race.fk_species_id) === String(selectedSpeciesId),
  );
  const speciesField = register("species_id", {
    required: "Dyreart er påkrævet.",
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
        const [
          racesResponse,
          speciesResponse,
          locationsResponse,
          rescuesResponse,
        ] = await Promise.all([
          fetch("http://localhost:3000/races", {
            signal: controller.signal,
          }),
          fetch("http://localhost:3000/species", {
            signal: controller.signal,
          }),
          fetch("http://localhost:3000/locations", {
            signal: controller.signal,
          }),
          fetch("http://localhost:3000/rescues?page_size=100", {
            signal: controller.signal,
          }),
        ]);

        if (
          !racesResponse.ok ||
          !speciesResponse.ok ||
          !locationsResponse.ok ||
          !rescuesResponse.ok
        ) {
          throw new Error("Formularens valg kunne ikke hentes.");
        }

        const [raceData, speciesData, locationData, rescueData] =
          await Promise.all([
            racesResponse.json(),
            speciesResponse.json(),
            locationsResponse.json(),
            rescuesResponse.json(),
          ]);
        setRaces(raceData);
        setSpecies(speciesData);
        setLocations(locationData);
        setRescues(rescueData.rescues);

        const values = formValues(rescue);
        if (rescue) {
          if (!values.fk_race_id) {
            values.fk_race_id =
              raceData.find(
                (race) =>
                  String(race.fk_species_id) === String(rescue.species_id) &&
                  race.name === rescue.race,
              )?.id ?? "";
          }
          if (!values.fk_location_id) {
            values.fk_location_id =
              locationData.find((location) => location.name === rescue.location)
                ?.id ?? "";
          }
          if (!values.fk_dependant_on_other_rescue_id) {
            values.fk_dependant_on_other_rescue_id =
              rescueData.rescues.find(
                (item) => item.name === rescue.dependant_on,
              )?.id ?? "";
          }
        }
        reset(values);
      } catch (error) {
        if (error.name !== "AbortError") setSubmitError(error.message);
      } finally {
        if (!controller.signal.aborted) setLoadingOptions(false);
      }
    };

    loadOptions();
    return () => controller.abort();
  }, [open, rescue, reset]);

  const closeModal = () => {
    reset(formValues(null));
    setSubmitError("");
    onClose();
  };

  const submitRescue = async (data) => {
    setSubmitError("");

    const payload = {
      name: data.name,
      arrival_date: data.arrival_date,
      sex: data.sex,
      sterile: data.sterile,
      img: rescue?.img ?? null,
      price: data.price === "" ? null : Number(data.price),
      weight: data.weight === "" ? null : Number(data.weight),
      color: data.color,
      birthday_date: data.birthday_date || null,
      tame: data.tame,
      child_friendly: data.child_friendly,
      other_animals: data.other_animals,
      fk_dependant_on_other_rescue_id:
        data.fk_dependant_on_other_rescue_id === ""
          ? null
          : Number(data.fk_dependant_on_other_rescue_id),
      fk_race_id: Number(data.fk_race_id),
      fk_location_id: Number(data.fk_location_id),
      notes: data.notes?.trim() || null,
    };

    for (const field of subtypeFields) {
      payload[field] = ["activity_level", "living_space"].includes(field)
        ? data[field]?.trim() || null
        : toNullableBoolean(data[field]);
    }

    try {
      const response = await fetch(
        isEditing
          ? `http://localhost:3000/rescues/${rescue.id}`
          : "http://localhost:3000/rescues",
        {
          method: isEditing ? "PUT" : "POST",
          headers: {"Content-Type": "application/json"},
          body: JSON.stringify(payload),
        },
      );
      if (!response.ok) {
        const body = await response.json().catch(() => null);
        throw new Error(
          body?.message ||
            (isEditing
              ? "Dyret kunne ikke opdateres."
              : "Dyret kunne ikke oprettes."),
        );
      }

      closeModal();
      onSaved();
    } catch (error) {
      setSubmitError(error.message);
    }
  };

  const selectSpecies = (event) => {
    speciesField.onChange(event);
    const unknownRace = races.find(
      (race) =>
        String(race.fk_species_id) === event.target.value &&
        race.name.toLowerCase() === "unknown",
    );
    setValue("fk_race_id", unknownRace?.id ?? "", {
      shouldValidate: true,
    });
  };

  return (
    <dialog
      ref={dialogRef}
      aria-labelledby="rescue-modal-title"
      aria-label={isEditing ? `Rediger ${rescue.name}` : "Opret nyt dyr"}
      onCancel={(event) => {
        event.preventDefault();
        closeModal();
      }}
      className="m-auto max-h-[calc(100vh-2rem)] w-[calc(100%-2rem)] max-w-2xl overflow-y-auto rounded-2xl p-6 shadow-xl backdrop:bg-black/50"
    >
      <div className="mb-5 flex items-center justify-between gap-4">
        <h2 id="rescue-modal-title">
          {isEditing ? `Rediger ${rescue.name}` : "Opret nyt dyr"}
        </h2>
        <button
          type="button"
          aria-label={
            isEditing
              ? `Luk redigering af ${rescue.name}`
              : "Luk oprettelse af dyr"
          }
          onClick={closeModal}
          className="px-2 py-1 text-lg"
        >
          ×
        </button>
      </div>

      <form
        aria-label={
          isEditing ? `Rediger oplysninger om ${rescue.name}` : "Opret nyt dyr"
        }
        onSubmit={handleSubmit(submitRescue)}
        className="space-y-5"
      >
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
          <label className="block text-sm">
            Navn *
            <input
              {...register("name", {required: "Navn er påkrævet."})}
              aria-label="Navn"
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
              aria-label="Ankomstdato"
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
              aria-label="Køn"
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
              aria-label="Farve"
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
            {errors.color && (
              <span className="text-red-700">{errors.color.message}</span>
            )}
          </label>

          <label className="block text-sm">
            Dyreart *
            <select
              {...speciesField}
              aria-label="Dyreart"
              onChange={selectSpecies}
              disabled={loadingOptions}
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            >
              <option value="">Vælg dyreart</option>
              {species.map((item) => (
                <option key={item.id} value={item.id}>
                  {item.name}
                </option>
              ))}
            </select>
            {errors.species_id && (
              <span className="text-red-700">{errors.species_id.message}</span>
            )}
          </label>

          <label className="block text-sm">
            Race *
            <select
              {...register("fk_race_id", {
                required: "Race er påkrævet.",
              })}
              aria-label="Race"
              disabled={loadingOptions || !selectedSpeciesId}
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2 disabled:bg-slate-100"
            >
              <option value="">Vælg race</option>
              {availableRaces.map((race) => (
                <option key={race.id} value={race.id}>
                  {race.name}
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
              aria-label="Lokation"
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
              aria-label="Fødselsdato"
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
          </label>

          <label className="block text-sm sm:col-span-2">
            Afhængig af
            <select
              {...register("fk_dependant_on_other_rescue_id")}
              aria-label="Dyret er afhængig af et andet dyr"
              disabled={loadingOptions}
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            >
              <option value="">Ikke afhængig af et andet dyr</option>
              {rescues
                .filter((item) => item.id !== rescue?.id)
                .map((item) => (
                  <option key={item.id} value={item.id}>
                    {item.name} ({item.species})
                  </option>
                ))}
            </select>
          </label>

          <label className="block text-sm">
            Vægt (kg)
            <input
              {...register("weight", {min: 0})}
              type="number"
              aria-label="Vægt i kilogram"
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
              aria-label="Adoptionspris"
              min="0"
              step="0.01"
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
          </label>
        </div>

        {subtypeFields.length > 0 && (
          <fieldset className="grid grid-cols-1 gap-4 rounded-xl border border-slate-300 p-4 sm:grid-cols-2">
            <legend className="px-2 text-sm font-semibold">
              Oplysninger for {selectedSpecies.name}
            </legend>
            {subtypeFields
              .filter((field) => field in subtypeLabels)
              .map((field) => (
                <label key={field} className="block text-sm">
                  {subtypeLabels[field]}
                  <select
                    {...register(field)}
                    aria-label={subtypeLabels[field]}
                    className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
                  >
                    <option value="">Ukendt</option>
                    <option value="true">Ja</option>
                    <option value="false">Nej</option>
                  </select>
                </label>
              ))}
            {subtypeFields.includes("activity_level") && (
              <label className="block text-sm">
                Aktivitetsniveau
                <input
                  {...register("activity_level", {maxLength: 50})}
                  aria-label="Aktivitetsniveau"
                  maxLength="50"
                  placeholder="Fx lav, middel eller høj"
                  className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
                />
              </label>
            )}
            {subtypeFields.includes("living_space") && (
              <label className="block text-sm">
                Boligkrav
                <input
                  {...register("living_space", {maxLength: 30})}
                  aria-label="Boligkrav"
                  maxLength="30"
                  placeholder="Fx lejlighed, hus eller land"
                  className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
                />
              </label>
            )}
          </fieldset>
        )}

        <fieldset className="grid grid-cols-2 gap-3 sm:grid-cols-4">
          <legend className="mb-2 text-sm">Egenskaber</legend>
          <label className="flex items-center gap-2 text-sm">
            <input
              {...register("sterile")}
              type="checkbox"
              aria-label="Steriliseret"
            />
            Steriliseret
          </label>
          <label className="flex items-center gap-2 text-sm">
            <input {...register("tame")} type="checkbox" aria-label="Tam" />
            Tam
          </label>
          <label className="flex items-center gap-2 text-sm">
            <input
              {...register("child_friendly")}
              type="checkbox"
              aria-label="Børnevenlig"
            />
            Børnevenlig
          </label>
          <label className="flex items-center gap-2 text-sm">
            <input
              {...register("other_animals")}
              type="checkbox"
              aria-label="Kan være sammen med andre dyr"
            />
            Andre dyr
          </label>
        </fieldset>

        <label className="block text-sm">
          Noter
          <textarea
            {...register("notes")}
            rows="3"
            aria-label="Noter om dyret"
            className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
          />
        </label>

        {submitError && (
          <p
            role="alert"
            aria-label="Fejl ved gemning af dyr"
            className="text-red-700"
          >
            {submitError}
          </p>
        )}

        <div className="flex justify-end gap-3">
          <button
            type="button"
            aria-label={
              isEditing
                ? "Annuller redigering af dyr"
                : "Annuller oprettelse af dyr"
            }
            onClick={closeModal}
            className="rounded-lg border border-black bg-white px-4 py-2"
          >
            Annuller
          </button>
          <button
            type="submit"
            aria-label={isEditing ? "Gem ændringer for dyret" : "Opret dyret"}
            disabled={isSubmitting || loadingOptions}
            className="rounded-lg border border-black bg-black px-4 py-2 text-white disabled:opacity-50"
          >
            {isSubmitting
              ? isEditing
                ? "Gemmer..."
                : "Opretter..."
              : isEditing
                ? "Gem ændringer"
                : "Opret dyr"}
          </button>
        </div>
      </form>
    </dialog>
  );
}

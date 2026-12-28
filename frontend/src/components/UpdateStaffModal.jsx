import { useEffect, useRef, useState } from "react";
import { useForm } from "react-hook-form";

const STAFF_URL = "http://localhost:3000/staff";
const LOCATIONS_URL = "http://localhost:3000/locations";

const emptyForm = {
  first_name: "",
  last_name: "",
  phone_number: "",
  email: "",
  img: "",
  fk_role_id: "",
  fk_location_id: "",
};

export default function UpdateStaffModal({
  open,
  staff,
  onClose,
  onUpdated,
}) {
  const dialogRef = useRef(null);
  const [locations, setLocations] = useState([]);
  const [loadingLocations, setLoadingLocations] = useState(false);
  const [locationsReady, setLocationsReady] = useState(false);
  const [error, setError] = useState("");

  const {
    register,
    handleSubmit,
    reset,
    formState: { errors, isSubmitting },
  } = useForm({
    defaultValues: emptyForm,
    mode: "onBlur",
    reValidateMode: "onBlur",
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

    async function loadLocations() {
      setLoadingLocations(true);
      setLocationsReady(false);
      setError("");

      try {
        const response = await fetch(LOCATIONS_URL, {
          signal: controller.signal,
        });
        const result = await response.json().catch(() => null);

        if (!response.ok) {
          throw new Error(result?.message || "Lokationer kunne ikke hentes.");
        }

        setLocations(result);
      } catch (requestError) {
        if (requestError.name !== "AbortError") {
          setError(requestError.message);
        }
      } finally {
        if (!controller.signal.aborted) {
          setLoadingLocations(false);
          setLocationsReady(true);
        }
      }
    }

    loadLocations();
    return () => controller.abort();
  }, [open]);

  useEffect(() => {
    if (!open || !staff || !locationsReady) return;

    reset({
      first_name: staff.first_name,
      last_name: staff.last_name,
      phone_number: staff.phone_number ?? "",
      email: staff.email,
      img: staff.img ?? "",
      fk_role_id: String(staff.fk_role_id),
      fk_location_id: String(staff.fk_location_id),
    });
  }, [open, staff, locationsReady, reset]);

  const closeModal = () => {
    reset(emptyForm);
    setError("");
    onClose();
  };

  const submitUpdate = async (data) => {
    setError("");

    const payload = {
      ...data,
      phone_number: data.phone_number.trim() || null,
      img: data.img.trim() || null,
      fk_role_id: Number(data.fk_role_id),
      fk_location_id: Number(data.fk_location_id),
    };

    try {
      const response = await fetch(`${STAFF_URL}/${staff.id}`, {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
      });
      const result = await response.json().catch(() => null);

      if (!response.ok) {
        throw new Error(result?.message || "Medarbejderen kunne ikke opdateres.");
      }

      closeModal();
      onUpdated();
    } catch (requestError) {
      setError(requestError.message);
    }
  };

  return (
    <dialog
      ref={dialogRef}
      aria-labelledby="update-staff-title"
      onCancel={(event) => {
        event.preventDefault();
        closeModal();
      }}
      className="m-auto max-h-[calc(100vh-2rem)] w-[calc(100%-2rem)] max-w-2xl overflow-y-auto rounded-2xl p-6 shadow-xl backdrop:bg-black/50"
    >
      <div className="mb-5 flex items-center justify-between gap-4">
        <h2 id="update-staff-title">Rediger medarbejder</h2>
        <button
          type="button"
          aria-label="Luk"
          onClick={closeModal}
          className="px-2 py-1 text-lg"
        >
          ×
        </button>
      </div>

      {loadingLocations && <p>Henter lokationer...</p>}

      <form onSubmit={handleSubmit(submitUpdate)} className="space-y-4">
        <label className="block">
          Fornavn
          <input
            {...register("first_name", {
              required: "Fornavn er påkrævet.",
              maxLength: { value: 50, message: "Maks. 50 tegn." },
            })}
            className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
          />
          {errors.first_name && (
            <span className="text-red-500">{errors.first_name.message}</span>
          )}
        </label>

        <label className="block">
          Efternavn
          <input
            {...register("last_name", {
              required: "Efternavn er påkrævet.",
              maxLength: { value: 50, message: "Maks. 50 tegn." },
            })}
            className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
          />
          {errors.last_name && (
            <span className="text-red-500">{errors.last_name.message}</span>
          )}
        </label>

        <label className="block">
          Telefon
          <input
            {...register("phone_number", {
              maxLength: { value: 11, message: "Maks. 11 tegn." },
            })}
            type="tel"
            className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
          />
          {errors.phone_number && (
            <span className="text-red-500">{errors.phone_number.message}</span>
          )}
        </label>

        <label className="block">
          E-mail
          <input
            {...register("email", { required: "E-mail er påkrævet." })}
            type="email"
            className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
          />
          {errors.email && (
            <span className="text-red-500">{errors.email.message}</span>
          )}
        </label>

        <label className="block">
          Billedsti (valgfrit)
          <input
            {...register("img")}
            className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
          />
        </label>

        <label className="block">
          Rolle
          <select
            {...register("fk_role_id", { required: "Vælg en rolle." })}
            className="block w-full rounded-lg border border-slate-300 p-2"
          >
            <option value="">Vælg rolle</option>
            <optgroup label="Management">
              <option value="1">Shelter manager</option>
            </optgroup>
            <optgroup label="Animal care">
              <option value="2">Animal caretaker</option>
              <option value="6">Volunteer</option>
            </optgroup>
            <optgroup label="Veterinary care">
              <option value="3">Veterinarian</option>
              <option value="4">Veterinary nurse</option>
            </optgroup>
            <optgroup label="Administration">
              <option value="5">Adoption coordinator</option>
              <option value="7">Receptionist</option>
            </optgroup>
            <optgroup label="Operations">
              <option value="8">Maintenance assistant</option>
            </optgroup>
          </select>
          {errors.fk_role_id && (
            <span className="text-red-500">{errors.fk_role_id.message}</span>
          )}
        </label>

        <label className="block">
          Lokation
          <select
            {...register("fk_location_id", { required: "Vælg en lokation." })}
            className="block w-full rounded-lg border border-slate-300 p-2"
          >
            <option value="">Vælg lokation</option>
            {locations.map((location) => (
              <option key={location.id} value={location.id}>
                {location.name}
              </option>
            ))}
          </select>
          {errors.fk_location_id && (
            <span className="text-red-500">
              {errors.fk_location_id.message}
            </span>
          )}
        </label>

        {error && (
          <p role="alert" className="text-red-700">
            Fejl: {error}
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
            disabled={isSubmitting || loadingLocations || !locationsReady}
            className="rounded-lg border border-black bg-black px-4 py-2 text-white disabled:opacity-50"
          >
            {isSubmitting ? "Gemmer..." : "Gem ændringer"}
          </button>
        </div>
      </form>
    </dialog>
  );
}
import { useEffect, useState } from "react";
import { useForm } from "react-hook-form"; // Styrer formularen og validering af inputfelter
import { useNavigate, useParams } from "react-router"; // useNavigate bruges til at navigere til en anden side, useParams bruges til at hente id fra URL'en

const STAFF_URL = "http://localhost:3000/staff";
const LOCATIONS_URL = "http://localhost:3000/locations";

export default function EditStaffPage() {
  const { id } = useParams(); // Hente og opdatere den rigige medarbejder
  const navigate = useNavigate(); // Bruges til at gå tilbage til medarbejderlisten efter vellykket opdatering
  const [locations, setLocations] = useState([]); // Listen af lokationer
  const [loading, setLoading] = useState(true); // Fortæller om siden stadig henter data fra API'et
  const [staffLoaded, setStaffLoaded] = useState(false); // Fortæller om medarbejderen er hentet korrekt fra API'et og klar til at blive vist i formularen
  const [error, setError] = useState(""); // Gemmer fejlbeskeder

  const {
    register,
    handleSubmit,
    reset,
    formState: { errors, isSubmitting },
  } = useForm({
    mode: "onBlur",
    reValidateMode: "onBlur",
  });

  useEffect(() => {
    let cancelled = false; // Forhindre komponenten i at opdatere data, hvis brugeren allerede er navigeret væk

    async function loadData() {
      try {
        const [staffResponse, locationsResponse] = await Promise.all([fetch(`${STAFF_URL}/${id}`), fetch(LOCATIONS_URL)]); // Henter begge GET, både staff ID og ALL locations

        const [person, allLocations] = await Promise.all([staffResponse.json(), locationsResponse.json()]); // Konverterer til JSON

        if (!staffResponse.ok) {
          throw new Error(person.message || "Medarbejderen kunne ikke hentes.");
        }

        if (!locationsResponse.ok) {
          throw new Error(allLocations.message || "Lokationer kunne ikke hentes.");
        }

        if (!cancelled) {
          setLocations(allLocations);
          reset({
            first_name: person.first_name,
            last_name: person.last_name,
            phone_number: person.phone_number?.trim() ?? "",
            email: person.email,
            img: person.img ?? "",
            fk_location: person.fk_location == null ? "" : String(person.fk_location),
          });
          setStaffLoaded(true);
        }
      } catch (err) {
        if (!cancelled) {
          setError(err.message);
        }
      } finally {
        if (!cancelled) {
          setLoading(false);
        }
      }
    }

    loadData();

    return () => {
      cancelled = true;
    };
  }, [id, reset]);

  async function onSubmit(data) {
    setError("");

    const staff = {
      ...data,
      phone_number: data.phone_number.trim() || null,
      img: data.img.trim() || null,
      fk_location: Number(data.fk_location),
    };

    try {
      const response = await fetch(`${STAFF_URL}/${id}`, {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(staff),
      });
      const result = await response.json();

      if (!response.ok) {
        throw new Error(result.message || "Medarbejderen kunne ikke opdateres.");
      }

      navigate("/medarbejdere");
    } catch (err) {
      setError(err.message);
    }
  }

  if (loading) {
    return <p>Henter medarbejder...</p>;
  }

  if (!staffLoaded) {
    return <p role="alert">Fejl: {error}</p>;
  }

  return (
    <section>
      <h1>Rediger medarbejder</h1>

      {error && <p role="alert">Fejl: {error}</p>}

      <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
        <label className="block">
          Fornavn
          <input
            {...register("first_name", {
              required: "Fornavn er påkrævet.",
              maxLength: { value: 50, message: "Maks. 50 tegn." },
            })}
            className="block w-full rounded-lg border border-slate-300 p-2"
          />
          {errors.first_name && <span className="text-red-500">{errors.first_name.message}</span>}
        </label>

        <label className="block">
          Efternavn
          <input
            {...register("last_name", {
              required: "Efternavn er påkrævet.",
              maxLength: { value: 50, message: "Maks. 50 tegn." },
            })}
            className="block w-full rounded-lg border border-slate-300 p-2"
          />
          {errors.last_name && <span className="text-red-500">{errors.last_name.message}</span>}
        </label>

        <label className="block">
          Telefon
          <input
            {...register("phone_number", {
              maxLength: { value: 11, message: "Maks. 11 tegn." },
            })}
            type="tel"
            className="block w-full rounded-lg border border-slate-300 p-2"
          />
          {errors.phone_number && <span className="text-red-500">{errors.phone_number.message}</span>}
        </label>

        <label className="block">
          E-mail
          <input
            {...register("email", { required: "E-mail er påkrævet." })}
            type="email"
            className="block w-full rounded-lg border border-slate-300 p-2"
          />
          {errors.email && <span className="text-red-500">{errors.email.message}</span>}
        </label>

        <label className="block">
          Billedsti (valgfrit)
          <input {...register("img")} className="block w-full rounded-lg border border-slate-300 p-2" />
        </label>

        <label className="block">
          Lokation
          <select {...register("fk_location", { required: "Vælg en lokation." })} className="block w-full rounded-lg border border-slate-300 p-2">
            <option value="">Vælg lokation</option>
            {locations.map((location) => (
              <option key={location.id} value={location.id}>
                {location.name}
              </option>
            ))}
          </select>
          {errors.fk_location && <span className="text-red-500">{errors.fk_location.message}</span>}
        </label>

        <button type="submit" disabled={isSubmitting} className="rounded-lg border border-black bg-black px-4 py-2 text-white disabled:opacity-50">
          {isSubmitting ? "Gemmer..." : "Gem ændringer"}
        </button>
      </form>
    </section>
  );
}

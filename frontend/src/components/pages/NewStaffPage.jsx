// import { useEffect, useState } from "react";
// import { useForm } from "react-hook-form";
// import { useNavigate } from "react-router";

// const STAFF_URL = "http://localhost:3000/staff";
// const LOCATIONS_URL = "http://localhost:3000/locations";

// export default function NewStaffPage() {
//   const navigate = useNavigate();
//   const [locations, setLocations] = useState([]);
//   const [error, setError] = useState("");
//   const [loadingLocations, setLoadingLocations] = useState(true);

//   const {
//     register,
//     handleSubmit,
//     formState: { errors, isSubmitting },
//   } = useForm({
//     mode: "onBlur",
//     reValidateMode: "onBlur",
//     defaultValues: {
//       phone_number: "",
//       fk_role_id: "",
//       fk_location_id: "",
//     },
//   });

//   useEffect(() => {
//     fetch(LOCATIONS_URL)
//       .then(async (response) => {
//         const data = await response.json();

//         if (!response.ok) {
//           throw new Error(data.message || "Lokationer kunne ikke hentes.");
//         }

//         return data;
//       })
//       .then(setLocations)
//       .catch((err) => setError(err.message))
//       .finally(() => setLoadingLocations(false));
//   }, []);

//   async function onSubmit(data) {
//     setError("");

//     const staff = {
//       ...data,
//       phone_number: data.phone_number.trim() || null,
//       img: null,
//       fk_role_id: Number(data.fk_role_id),
//       fk_location_id: Number(data.fk_location_id),
//     };

//     try {
//       const response = await fetch(STAFF_URL, {
//         method: "POST",
//         headers: { "Content-Type": "application/json" },
//         body: JSON.stringify(staff),
//       });
//       const result = await response.json();

//       if (!response.ok) {
//         throw new Error(result.message || "Medarbejderen kunne ikke oprettes.");
//       }

//       navigate("/medarbejdere");
//     } catch (err) {
//       setError(err.message);
//     }
//   }

//   return (
//     <section>
//       <h1>Opret medarbejder</h1>

//       {error && <p role="alert">Fejl: {error}</p>}
//       {loadingLocations && <p>Henter lokationer...</p>}

//       <form onSubmit={handleSubmit(onSubmit)} className="space-y-4">
//         <label className="block">
//           Fornavn
//           <input
//             {...register("first_name", {
//               required: "Fornavn er påkrævet.",
//               maxLength: { value: 50, message: "Maks. 50 tegn." },
//             })}
//             className="block w-full rounded-lg border border-slate-300 p-2"
//           />
//           {errors.first_name && <span className="text-red-500">{errors.first_name.message}</span>}
//         </label>

//         <label className="block">
//           Efternavn
//           <input
//             {...register("last_name", {
//               required: "Efternavn er påkrævet.",
//               maxLength: { value: 50, message: "Maks. 50 tegn." },
//             })}
//             className="block w-full rounded-lg border border-slate-300 p-2"
//           />
//           {errors.last_name && <span className="text-red-500">{errors.last_name.message}</span>}
//         </label>

//         <label className="block">
//           Telefon
//           <input
//             {...register("phone_number", {
//               maxLength: { value: 11, message: "Maks. 11 tegn." },
//             })}
//             type="tel"
//             className="block w-full rounded-lg border border-slate-300 p-2"
//           />
//           {errors.phone_number && <span className="text-red-500">{errors.phone_number.message}</span>}
//         </label>

//         <label className="block">
//           E-mail
//           <input
//             {...register("email", { required: "E-mail er påkrævet." })}
//             type="email"
//             className="block w-full rounded-lg border border-slate-300 p-2"
//           />
//           {errors.email && <span className="text-red-500">{errors.email.message}</span>}
//         </label>

//         <label className="block">
//           Rolle
//           <select {...register("fk_role_id", { required: "Vælg en rolle." })} className="block w-full rounded-lg border border-slate-300 p-2">
//             <option value="">Vælg rolle</option>
//             <optgroup label="Management">
//               <option value="1">Shelter manager</option>
//             </optgroup>
//             <optgroup label="Animal care">
//               <option value="2">Animal caretaker</option>
//               <option value="6">Volunteer</option>
//             </optgroup>
//             <optgroup label="Veterinary care">
//               <option value="3">Veterinarian</option>
//               <option value="4">Veterinary nurse</option>
//             </optgroup>
//             <optgroup label="Administration">
//               <option value="5">Adoption coordinator</option>
//               <option value="7">Receptionist</option>
//             </optgroup>
//             <optgroup label="Operations">
//               <option value="8">Maintenance assistant</option>
//             </optgroup>
//           </select>
//           {errors.fk_role_id && <span className="text-red-500">{errors.fk_role_id.message}</span>}
//         </label>

//         <label className="block">
//           Lokation
//           <select {...register("fk_location_id", { required: "Vælg en lokation." })} className="block w-full rounded-lg border border-slate-300 p-2">
//             <option value="">Vælg lokation</option>
//             {locations.map((location) => (
//               <option key={location.id} value={location.id}>
//                 {location.name}
//               </option>
//             ))}
//           </select>
//           {errors.fk_location_id && <span className="text-red-500">{errors.fk_location_id.message}</span>}
//         </label>

//         <button
//           type="submit"
//           disabled={isSubmitting || loadingLocations || locations.length === 0}
//           className="rounded-lg border border-black bg-black px-4 py-2 text-white disabled:opacity-50">
//           {isSubmitting ? "Gemmer..." : "Opret medarbejder"}
//         </button>
//       </form>
//     </section>
//   );
// }

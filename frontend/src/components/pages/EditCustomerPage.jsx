// import { useEffect, useState } from "react";
// import { useForm } from "react-hook-form";
// import { useNavigate, useParams } from "react-router";

// const API_URL = "http://localhost:3000/customers";

// export default function EditCustomerPage() {
//   const { id } = useParams();
//   const navigate = useNavigate();
//   const [loading, setLoading] = useState(true);
//   const [customerLoaded, setCustomerLoaded] = useState(false);
//   const [error, setError] = useState("");
//   const {
//     register,
//     handleSubmit,
//     reset,
//     formState: { errors, isSubmitting },
//   } = useForm();

//   useEffect(() => {
//     let cancelled = false;

//     async function loadCustomer() {
//       try {
//         const response = await fetch(`${API_URL}/${id}`);
//         const customer = await response.json();

//         if (!response.ok) {
//           throw new Error(customer.message || "Kunne ikke hente kunden.");
//         }

//         if (!cancelled) {
//           reset({
//             first_name: customer.first_name,
//             last_name: customer.last_name,
//             phone_number: customer.phone_number,
//             email: customer.email,
//             birthday_date: String(customer.birthday_date).slice(0, 10),
//             address: {
//               street: customer.address.street,
//               house_number: customer.address.house_number,
//               floor: customer.address.floor ?? "",
//               door: customer.address.door ?? "",
//               post_code: customer.address.post_code,
//               city: customer.address.city,
//               country: customer.address.country,
//             },
//           });
//           setCustomerLoaded(true);
//         }
//       } catch (err) {
//         if (!cancelled) {
//           setError(err.message);
//         }
//       } finally {
//         if (!cancelled) {
//           setLoading(false);
//         }
//       }
//     }

//     loadCustomer();

//     return () => {
//       cancelled = true;
//     };
//   }, [id, reset]);

//   async function onSubmit(data) {
//     setError("");

//     try {
//       const response = await fetch(`${API_URL}/${id}`, {
//         method: "PATCH",
//         headers: { "Content-Type": "application/json" },
//         body: JSON.stringify(data),
//       });
//       const result = await response.json();

//       if (!response.ok) {
//         throw new Error(result.message || "Kunne ikke opdatere kunden.");
//       }

//       navigate("/kunder");
//     } catch (err) {
//       setError(err.message);
//     }
//   }

//   if (loading) {
//     return <p>Henter kunde...</p>;
//   }

//   if (!customerLoaded) {
//     return <p>Fejl: {error}</p>;
//   }

//   return (
//     <section>
//       <h1>Rediger kunde</h1>

//       {error && <p role="alert">Fejl: {error}</p>}

//       <form onSubmit={handleSubmit(onSubmit)} className="space-y-6">
//         <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
//           <label className="block">
//             Fornavn
//             <input
//               {...register("first_name", { required: "Fornavn er påkrævet." })}
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.first_name && <span className="text-red-500">{errors.first_name.message}</span>}
//           </label>

//           <label className="block">
//             Efternavn
//             <input
//               {...register("last_name", { required: "Efternavn er påkrævet." })}
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.last_name && <span className="text-red-500">{errors.last_name.message}</span>}
//           </label>

//           <label className="block">
//             Telefonnummer
//             <input
//               {...register("phone_number", {
//                 required: "Telefonnummer er påkrævet.",
//               })}
//               type="tel"
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.phone_number && <span className="text-red-500">{errors.phone_number.message}</span>}
//           </label>

//           <label className="block">
//             E-mail
//             <input
//               {...register("email", { required: "E-mail er påkrævet." })}
//               type="email"
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.email && <span className="text-red-500">{errors.email.message}</span>}
//           </label>

//           <label className="block">
//             Fødselsdato
//             <input
//               {...register("birthday_date", {
//                 required: "Fødselsdato er påkrævet.",
//               })}
//               type="date"
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.birthday_date && <span className="text-red-500">{errors.birthday_date.message}</span>}
//           </label>
//         </div>

//         <div className="grid grid-cols-1 gap-4 md:grid-cols-4">
//           <label className="block">
//             Vej
//             <input
//               {...register("address.street", { required: "Vej er påkrævet." })}
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.address?.street && <span className="text-red-500">{errors.address.street.message}</span>}
//           </label>

//           <label className="block">
//             Husnummer
//             <input
//               {...register("address.house_number", {
//                 required: "Husnummer er påkrævet.",
//               })}
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.address?.house_number && <span className="text-red-500">{errors.address.house_number.message}</span>}
//           </label>

//           <label className="block">
//             Etage
//             <input {...register("address.floor")} className="block w-full rounded-lg border border-slate-300 p-2" />
//           </label>

//           <label className="block">
//             Dør
//             <input {...register("address.door")} className="block w-full rounded-lg border border-slate-300 p-2" />
//           </label>
//         </div>

//         <div className="grid grid-cols-1 gap-4 md:grid-cols-3">
//           <label className="block">
//             By
//             <input {...register("address.city", { required: "By er påkrævet." })} className="block w-full rounded-lg border border-slate-300 p-2" />
//             {errors.address?.city && <span className="text-red-500">{errors.address.city.message}</span>}
//           </label>

//           <label className="block">
//             Postnummer
//             <input
//               {...register("address.post_code", {
//                 required: "Postnummer er påkrævet.",
//               })}
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.address?.post_code && <span className="text-red-500">{errors.address.post_code.message}</span>}
//           </label>

//           <label className="block">
//             Landekode
//             <input
//               {...register("address.country", {
//                 required: "Landekode er påkrævet.",
//               })}
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.address?.country && <span className="text-red-500">{errors.address.country.message}</span>}
//           </label>
//         </div>

//         <button type="submit" disabled={isSubmitting} className="rounded-lg border border-black bg-black px-4 py-2 text-white disabled:opacity-50">
//           {isSubmitting ? "Gemmer..." : "Gem ændringer"}
//         </button>
//       </form>
//     </section>
//   );
// }

// import { useForm } from "react-hook-form";

// import { useState } from "react";
// import { useNavigate } from "react-router";

// export default function NewCustomerPage() {
//   const {
//     register,
//     handleSubmit,
//     formState: { errors, isSubmitting },
//   } = useForm({
//     mode: "onBlur",
//     reValidateMode: "onBlur",
//     defaultValues: {
//       address: { country: "DK" },
//     },
//   });

//   const navigate = useNavigate();
//   const [submitError, setSubmitError] = useState("");

//   async function onSubmit(data) {
//     setSubmitError("");

//     const customer = {
//       ...data,
//       address: {
//         ...data.address,
//         floor: data.address.floor || null,
//         door: data.address.door || null,
//       },
//     };

//     try {
//       const response = await fetch("http://localhost:3000/customers", {
//         method: "POST",
//         headers: { "Content-Type": "application/json" },
//         body: JSON.stringify(customer),
//       });

//       const result = await response.json();

//       if (!response.ok) {
//         throw new Error(result.message || "Kunden kunne ikke oprettes.");
//       }

//       navigate("/kunder");
//     } catch (error) {
//       setSubmitError(error.message);
//     }
//   }

//   return (
//     <section>
//       <h1>Opret ny kunde</h1>
//       {submitError && <p role="alert">Fejl: {submitError}</p>}
//       <form onSubmit={handleSubmit(onSubmit)} className="space-y-6">
//         <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
//           <label className="block">
//             Fornavn
//             <span className="text-red-500" aria-hidden="true">
//               *
//             </span>
//             <input
//               {...register("first_name", { required: "Fornavn er påkrævet." })}
//               type="text"
//               placeholder="Fornavn"
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.first_name && <span className="text-red-500">{errors.first_name.message}</span>}
//           </label>

//           <label className="block">
//             Efternavn
//             <span className="text-red-500" aria-hidden="true">
//               *
//             </span>
//             <input
//               {...register("last_name", { required: "Efternavn er påkrævet." })}
//               type="text"
//               placeholder="Efternavn"
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.last_name && <span className="text-red-500">{errors.last_name.message}</span>}
//           </label>

//           <label className="block">
//             Telefonnummer
//             <span className="text-red-500" aria-hidden="true">
//               *
//             </span>
//             <input
//               {...register("phone_number", { required: "Telefonnummer er påkrævet." })}
//               type="tel"
//               placeholder="Telefonnummer"
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.phone_number && <span className="text-red-500">{errors.phone_number.message}</span>}
//           </label>

//           <label className="block">
//             E-mail
//             <span className="text-red-500" aria-hidden="true">
//               *
//             </span>
//             <input
//               {...register("email", { required: "E-mail er påkrævet." })}
//               type="email"
//               placeholder="E-mail"
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.email && <span className="text-red-500">{errors.email.message}</span>}
//           </label>

//           <label className="block">
//             Fødselsdato
//             <span className="text-red-500" aria-hidden="true">
//               *
//             </span>
//             <input
//               {...register("birthday_date", { required: "Fødselsdato er påkrævet." })}
//               type="date"
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.birthday_date && <span className="text-red-500">{errors.birthday_date.message}</span>}
//           </label>
//         </div>

//         <div className="grid grid-cols-1 gap-4 md:grid-cols-4">
//           <label className="block">
//             Vej
//             <span className="text-red-500" aria-hidden="true">
//               *
//             </span>
//             <input
//               {...register("address.street", { required: "Vej er påkrævet." })}
//               type="text"
//               placeholder="Vej"
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.address?.street && <span className="text-red-500">{errors.address.street.message}</span>}
//           </label>

//           <label className="block">
//             Husnummer
//             <span className="text-red-500" aria-hidden="true">
//               *
//             </span>
//             <input
//               {...register("address.house_number", { required: "Husnummer er påkrævet." })}
//               type="text"
//               placeholder="Husnummer"
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.address?.house_number && <span className="text-red-500">{errors.address.house_number.message}</span>}
//           </label>

//           <label className="block">
//             Etage
//             <input {...register("address.floor")} type="text" placeholder="Etage" className="block w-full rounded-lg border border-slate-300 p-2" />
//           </label>

//           <label className="block">
//             Dør
//             <input {...register("address.door")} type="text" placeholder="Dør" className="block w-full rounded-lg border border-slate-300 p-2" />
//           </label>
//         </div>

//         <div className="grid grid-cols-1 gap-4 md:grid-cols-3">
//           <label className="block">
//             By
//             <span className="text-red-500" aria-hidden="true">
//               *
//             </span>
//             <input
//               {...register("address.city", { required: "By er påkrævet." })}
//               type="text"
//               placeholder="By"
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.address?.city && <span className="text-red-500">{errors.address.city.message}</span>}
//           </label>

//           <label className="block">
//             Postnummer
//             <span className="text-red-500" aria-hidden="true">
//               *
//             </span>
//             <input
//               {...register("address.post_code", { required: "Postnummer er påkrævet." })}
//               type="text"
//               placeholder="Postnummer"
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.address?.post_code && <span className="text-red-500">{errors.address.post_code.message}</span>}
//           </label>

//           <label className="block">
//             Landekode
//             <span className="text-red-500" aria-hidden="true">
//               *
//             </span>
//             <input
//               {...register("address.country", { required: "Landekode er påkrævet." })}
//               type="text"
//               placeholder="Landekode"
//               className="block w-full rounded-lg border border-slate-300 p-2"
//             />
//             {errors.address?.country && <span className="text-red-500">{errors.address.country.message}</span>}
//           </label>
//         </div>

//         <div className="flex justify-end">
//           <button
//             type="submit"
//             disabled={isSubmitting}
//             className="rounded-lg border border-black bg-black px-4 py-2 text-white underline-offset-4 hover:underline">
//             {isSubmitting ? "Gemmer..." : "Opret kunde"}
//           </button>
//         </div>
//       </form>
//     </section>
//   );
// }

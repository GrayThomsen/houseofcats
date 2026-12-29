import {useEffect, useRef, useState} from "react";
import {useForm} from "react-hook-form";

export default function CreateCustomerModal({open, onClose, onCreated}) {
  const dialogRef = useRef(null);
  const [submitError, setSubmitError] = useState("");

  const {
    register,
    handleSubmit,
    reset,
    formState: {errors, isSubmitting},
  } = useForm({
    defaultValues: {
      address: {country: "DK"},
    },
  });

  useEffect(() => {
    const dialog = dialogRef.current;
    if (!dialog) return;

    if (open && !dialog.open) dialog.showModal();
    if (!open && dialog.open) dialog.close();
  }, [open]);

  const closeModal = () => {
    reset({address: {country: "DK"}});
    setSubmitError("");
    onClose();
  };

  const submitCustomer = async (data) => {
    setSubmitError("");

    const customer = {
      ...data,
      address: {
        ...data.address,
        floor: data.address.floor || null,
        door: data.address.door || null,
      },
    };

    try {
      const response = await fetch("http://localhost:3000/customers", {
        method: "POST",
        headers: {"Content-Type": "application/json"},
        body: JSON.stringify(customer),
      });

      const result = await response.json().catch(() => null);

      if (!response.ok) {
        throw new Error(result?.message || "Kunden kunne ikke oprettes.");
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
      aria-labelledby="create-customer-title"
      onCancel={(event) => {
        event.preventDefault();
        closeModal();
      }}
      className="m-auto max-h-[calc(100vh-2rem)] w-[calc(100%-2rem)] max-w-3xl overflow-y-auto rounded-2xl p-6 shadow-xl backdrop:bg-black/50"
    >
      <div className="mb-5 flex items-center justify-between gap-4">
        <h2 id="create-customer-title">Opret ny kunde</h2>
        <button
          type="button"
          aria-label="Luk"
          onClick={closeModal}
          className="px-2 py-1 text-lg"
        >
          ×
        </button>
      </div>

      <form onSubmit={handleSubmit(submitCustomer)} className="space-y-6">
        <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
          <label className="block">
            Fornavn
            <input
              {...register("first_name", {required: "Fornavn er påkrævet."})}
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
            {errors.first_name && (
              <span className="text-red-500">{errors.first_name.message}</span>
            )}
          </label>

          <label className="block">
            Efternavn
            <input
              {...register("last_name", {required: "Efternavn er påkrævet."})}
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
            {errors.last_name && (
              <span className="text-red-500">{errors.last_name.message}</span>
            )}
          </label>

          <label className="block">
            Telefonnummer
            <input
              {...register("phone_number", {
                required: "Telefonnummer er påkrævet.",
              })}
              type="tel"
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
            {errors.phone_number && (
              <span className="text-red-500">
                {errors.phone_number.message}
              </span>
            )}
          </label>

          <label className="block">
            E-mail
            <input
              {...register("email", {required: "E-mail er påkrævet."})}
              type="email"
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
            {errors.email && (
              <span className="text-red-500">{errors.email.message}</span>
            )}
          </label>

          <label className="block">
            Fødselsdato
            <input
              {...register("birthday_date", {
                required: "Fødselsdato er påkrævet.",
              })}
              type="date"
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
            {errors.birthday_date && (
              <span className="text-red-500">
                {errors.birthday_date.message}
              </span>
            )}
          </label>
        </div>

        <div className="grid grid-cols-1 gap-4 md:grid-cols-4">
          <label className="block">
            Vej
            <input
              {...register("address.street", {required: "Vej er påkrævet."})}
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
            {errors.address?.street && (
              <span className="text-red-500">
                {errors.address.street.message}
              </span>
            )}
          </label>

          <label className="block">
            Husnummer
            <input
              {...register("address.house_number", {
                required: "Husnummer er påkrævet.",
              })}
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
            {errors.address?.house_number && (
              <span className="text-red-500">
                {errors.address.house_number.message}
              </span>
            )}
          </label>

          <label className="block">
            Etage
            <input
              {...register("address.floor")}
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
          </label>

          <label className="block">
            Dør
            <input
              {...register("address.door")}
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
          </label>
        </div>

        <div className="grid grid-cols-1 gap-4 md:grid-cols-3">
          <label className="block">
            By
            <input
              {...register("address.city", {required: "By er påkrævet."})}
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
            {errors.address?.city && (
              <span className="text-red-500">
                {errors.address.city.message}
              </span>
            )}
          </label>

          <label className="block">
            Postnummer
            <input
              {...register("address.post_code", {
                required: "Postnummer er påkrævet.",
              })}
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
            {errors.address?.post_code && (
              <span className="text-red-500">
                {errors.address.post_code.message}
              </span>
            )}
          </label>

          <label className="block">
            Landekode
            <input
              {...register("address.country", {
                required: "Landekode er påkrævet.",
              })}
              className="mt-1 block w-full rounded-lg border border-slate-300 p-2"
            />
            {errors.address?.country && (
              <span className="text-red-500">
                {errors.address.country.message}
              </span>
            )}
          </label>
        </div>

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
            {isSubmitting ? "Opretter..." : "Opret kunde"}
          </button>
        </div>
      </form>
    </dialog>
  );
}

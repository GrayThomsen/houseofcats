import { useEffect, useRef, useState } from "react";
import { useForm } from "react-hook-form";

export default function AdoptionInformationModal({ open, customer, onClose, onUpdated }) {
  const dialogRef = useRef(null);
  const [error, setError] = useState("");

  const {
    register,
    handleSubmit,
    reset,
    formState: { errors, isSubmitting },
  } = useForm();

  useEffect(() => {
    const dialog = dialogRef.current;
    if (!dialog) return;

    if (open && !dialog.open) dialog.showModal();
    if (!open && dialog.open) dialog.close();
  }, [open]);

  useEffect(() => {
    if (!open || !customer) return;

    reset({
      first_name: customer.first_name,
      last_name: customer.last_name,
      phone_number: customer.phone_number,
      email: customer.email,
      birthday_date: String(customer.birthday_date).slice(0, 10),
      address: {
        street: customer.address.street,
        house_number: customer.address.house_number,
        floor: customer.address.floor ?? "",
        door: customer.address.door ?? "",
        post_code: customer.address.post_code,
        city: customer.address.city,
        country: customer.address.country,
      },
    });
    setError("");
  }, [open, customer, reset]);

  const closeModal = () => {
    reset();
    setError("");
    onClose();
  };

  const submitUpdate = async (data) => {
    setError("");

    const payload = {
      ...data,
      address: {
        ...data.address,
        floor: data.address.floor || null,
        door: data.address.door || null,
      },
    };

    try {
      const response = await fetch(`http://localhost:3000/customers/${customer.id}`, {
        method: "PUT",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
      });

      const result = await response.json().catch(() => null);

      if (!response.ok) {
        throw new Error(result?.message || "Kunne ikke opdatere kunden.");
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
      aria-labelledby="update-customer-title"
      onCancel={(event) => {
        event.preventDefault();
        closeModal();
      }}
      className="m-auto max-h-[calc(100vh-2rem)] w-[calc(100%-2rem)] max-w-3xl overflow-y-auto rounded-2xl p-6 shadow-xl backdrop:bg-black/50"
    >
      <button type="button" aria-label="Luk" onClick={closeModal} className="px-2 py-1 text-lg">
        ×
      </button>
    </dialog>
  );
}

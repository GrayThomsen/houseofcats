// Til test af ConfirmationPopup.jsx
import {useState} from "react";
import ConfirmationPopup from "./ConfirmationPopup.jsx";
//

// import Button from "./Button.jsx";

export default function CustomersList({ customers, onDelete, onEdit, onBlacklist }) {
  const [customerToDelete, setCustomerToDelete] = useState(null);

  if (customers.length === 0) {
    return <p>Der er ingen kunder at vise.</p>;
  }

  return (
    <ul className="space-y-3">
      {customers.map((customer) => (
        <li
          key={customer.id}
          className="flex flex-col gap-2 rounded-2xl border border-slate-300 p-4 md:flex-row md:flex-wrap md:items-center md:gap-x-8"
        >
          <h2 className="font-normal">
            {customer.first_name} {customer.last_name}
          </h2>
          {customer.is_blacklisted && (
            <span tabIndex={0} className="group relative w-fit rounded border border-red-400 bg-red-100 px-2 py-1 text-sm text-red-800">
              På blacklist
              <span className="absolute left-0 top-8 z-10 hidden w-48 rounded bg-black p-2 text-white group-hover:block group-focus:block">
                {customer.blacklist_reason || "Ingen begrundelse angivet"}
              </span>
            </span>
          )}

          <span>{customer.email}</span>
          <span>Telefon: {customer.phone_number}</span>
          <span>
            Adresse: {customer.address.street} {customer.address.house_number}
            {/* Hvis det er lejlighed, udfyldes floor og door, hvis hus, så vises kun house_number */}
            {customer.address.floor &&
              customer.address.door &&
              `, ${customer.address.floor}. ${customer.address.door}.`}
            , {customer.address.post_code} {customer.address.city},{" "}
            {customer.address.country}
          </span>
          <span>Fødselsdato: {customer.birthday_date}</span>
          <span>Oprettet: {customer.created_at_date}</span>
          <button
            type="button"
            className="inline-flex items-center gap-2 self-end rounded-lg bg-red-500 px-4 py-2 text-white md:ml-auto hover:bg-red-600"
            onClick={() => setCustomerToDelete(customer)}
          >
            <span className="material-symbols-outlined" aria-hidden="true">
              delete
            </span>
            Slet
          </button>
          <button
            type="button"
            onClick={() => onEdit(customer)}
            className="rounded-lg border border-black bg-white px-4 py-2"
          >
            Opdater
          </button>
          <ConfirmationPopup
            open={customerToDelete?.id === customer.id}
            title="Slet kunde?"
            message={`Vil du slette ${customer.first_name} ${customer.last_name}?`}
            confirmText="Slet"
            onCancel={() => setCustomerToDelete(null)}
            onConfirm={async () => {
              await onDelete(customer.id);
              setCustomerToDelete(null);
            }}
          />
        </li>
      ))}
    </ul>
  );
}

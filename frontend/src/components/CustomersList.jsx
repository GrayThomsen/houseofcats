// Til test af ConfirmationPopup.jsx
import { useState } from "react";
import ConfirmationPopup from "./ConfirmationPopup.jsx";
//

export default function CustomersList({ customers }) {
  if (customers.length === 0) {
    return <p>Der er ingen kunder at vise.</p>;
  }
  const [showDialog, setShowDialog] = useState(false);

  return (
    <ul className="space-y-3">
      {customers.map((customer) => (
        <li
          key={customer.id}
          className="flex flex-col gap-2 rounded-2xl border border-slate-300 p-4 md:flex-row md:flex-wrap md:items-center md:gap-x-8">
          <h2 className="font-normal">
            {customer.first_name} {customer.last_name}
          </h2>

          <span>{customer.email}</span>
          <span>Telefon: {customer.phone_number}</span>

          <span>
            Adresse: {customer.address.street} {customer.address.house_number}
            {/* Hvis det er lejlighed, udfyldes floor og door, hvis hus, så vises kun house_number */}
            {customer.address.floor && customer.address.door && `, ${customer.address.floor}. ${customer.address.door}.`},{" "}
            {customer.address.post_code} {customer.address.city}, {customer.address.country}
          </span>

          <span>Fødselsdato: {customer.birthday}</span>
          <span>Oprettet: {customer.created_at_date}</span>
          <button
            type="button"
            className="inline-flex items-center gap-2 self-end rounded-lg bg-red-500 px-4 py-2 text-white md:ml-auto hover:bg-red-600"
            onClick={() => setShowDialog(true)}>
            <span className="material-symbols-outlined" aria-hidden="true">
              delete
            </span>
            Slet
          </button>

          <ConfirmationPopup
            open={showDialog}
            title="Er du sikker?"
            message="Dette er kun en test af pop-up-vinduet."
            onCancel={() => setShowDialog(false)}
            onConfirm={() => {
              console.log("Bekræftet");
              setShowDialog(false);
            }}
          />
        </li>
      ))}
    </ul>
  );
}

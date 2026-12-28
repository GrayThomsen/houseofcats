import { useState } from "react";
// import Button from "./Button.jsx";
import ConfirmationPopup from "./ConfirmationPopup.jsx";

export default function StaffList({ staff, onDelete, onEdit }) {
  const [staffToDelete, setStaffToDelete] = useState(null);

  if (staff.length === 0) {
    return <p>Der er ingen medarbejdere at vise.</p>;
  }

  return (
    <ul className="space-y-3">
      {staff.map((person) => (
        <li
          key={person.id}
          className="flex flex-col gap-2 rounded-2xl border border-slate-300 p-4 md:flex-row md:flex-wrap md:items-center md:gap-x-8">
          <h2>
            {person.first_name} {person.last_name}
          </h2>

          <span>{person.email}</span>
          <span>Telefon: {person.phone_number || "Ikke oplyst"}</span>
          <span>Rolle: {person.role_title}</span>
          <span>Lokation: {person.location_name}</span>

          <div className="flex gap-2 self-end md:ml-auto">
            <button type="button" onClick={() => onEdit(person)} className="rounded-lg border border-black bg-white px-4 py-2">
              Opdater
            </button>

            <button
              type="button"
              className="inline-flex items-center gap-2 self-end rounded-lg bg-red-500 px-4 py-2 text-white md:ml-auto hover:bg-red-600"
              onClick={() => setStaffToDelete(person)}>
              <span className="material-symbols-outlined" aria-hidden="true">
                delete
              </span>
              Slet
            </button>
          </div>

          <ConfirmationPopup
            open={staffToDelete?.id === person.id}
            title="Slet medarbejder?"
            message={`Vil du slette ${person.first_name} ${person.last_name}?`}
            confirmText="Slet"
            onCancel={() => setStaffToDelete(null)}
            onConfirm={async () => {
              await onDelete(person.id);
              setStaffToDelete(null);
            }}
          />
        </li>
      ))}
    </ul>
  );
}

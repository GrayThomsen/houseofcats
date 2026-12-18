import CustomersList from "../CustomersList.jsx";

// Til test af ConfirmationPopup.jsx
// import { useState } from "react";
// import ConfirmationPopup from "../ConfirmationPopup.jsx";
//

import Button from "../Button.jsx";

const customers = [
  {
    id: 1,
    first_name: "Anna",
    last_name: "Jensen",
    phone_number: "12345678",
    address: {
      street: "Kattegade",
      house_number: "12",
      post_code: "1000",
      city: "København",
      country: "DK",
    },
    email: "anna@example.com",
    birthday: "1990-01-01",
    created_at_date: "2023-01-01",
  },
  {
    id: 2,
    first_name: "Mikkel",
    last_name: "Hansen",
    phone_number: "87654321",
    address: {
      street: "Dyrevej",
      house_number: "5",
      floor: "2",
      door: "th",
      post_code: "8000",
      city: "Aarhus",
      country: "DK",
    },
    email: "mikkel@example.com",
    birthday: "1985-05-15",
    created_at_date: "2023-02-15",
  },
];

export default function CustomersPage() {
  // const [showDialog, setShowDialog] = useState(false);
  return (
    <section>
      <div className="mb-6 flex items-center justify-between">
        <h1>Kunder</h1>
        <Button to="/kunder/ny">Opret ny kunde</Button>
      </div>
      <CustomersList customers={customers} />

      {/* <button type="button" onClick={() => setShowDialog(true)}>
        Test pop-up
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
      /> */}
    </section>
  );
}

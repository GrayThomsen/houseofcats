export default function LocationsList({ locations }) {
  // Her modtager LocationsList proppen locations fra LocationsPage

  if (locations.length === 0) {
    return <p>Der er ingen lokationer at vise.</p>;
  }

  return (
    <ul className="space-y-3">
      {/* locations er hele listen, location er en location fra listen*/}
      {locations.map((location) => (
        <li
          key={location.id}
          className="flex flex-col gap-2 rounded-2xl border border-slate-300 p-4 md:flex-row md:flex-wrap md:items-center md:gap-x-8">
          <h2>{location.name}</h2>
          <span>Telefon: {location.phone_number}</span>
          <span>{location.email}</span>
          <span>CVR: {location.cvr_number}</span>
          {location.ean_number && <span>EAN: {location.ean_number}</span>}
        </li>
      ))}
    </ul>
  );
}

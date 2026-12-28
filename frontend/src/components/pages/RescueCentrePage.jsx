// Dette er vores /dyreinternat page

import Button from "../Button.jsx";

const adoptions = [
  {
    id: 1,
    name: "Mille",
    species: "Kat",
    races: "Huskat",
    status: "Kan adopteres",
    images: null,
  },
  {
    id: 2,
    name: "Bølle",
    species: "Hund",
    races: "Labrador",
    status: "Midlertidig utilgængelig",
    images: null,
  },
  {
    id: 3,
    name: "Fido",
    species: "Hund",
    races: "Golden Retriever",
    status: "Ikke tilgængelig for adoption",
    images: null,
  },
];

export default function RescueCentrePage() {
  return (
    <section>
      <div className="mb-6 flex items-center justify-between">
        <h1>Adoptioner</h1>
        <Button to="/adoptioner/ansøgninger">Opret dyr</Button>
      </div>

      <ul className="space-y-3">
        {adoptions.map((adoption) => (
          <li
            key={adoption.id}
            className="flex flex-col gap-2 rounded-2xl border border-slate-300 p-4 md:flex-row md:flex-wrap md:items-center md:gap-x-8">
            <div className="h-24 w-24 shrink-0 overflow-hidden rounded-xl bg-slate-100">
              {adoption.image ? (
                <img src={adoption.image} alt={`Billede af ${adoption.name}`} className="h-full w-full object-cover" />
              ) : (
                <div className="grid h-full place-items-center text-sm text-slate-500">Intet billede</div>
              )}
            </div>
            <h2 className="font-normal">{adoption.name}</h2>

            <span>Dyreart: {adoption.species}</span>
            <span>Race: {adoption.races}</span>
            <span
              className={`self-end rounded-full px-3 py-1 text-sm md:ml-auto ${
                adoption.status === "Kan adopteres"
                  ? "bg-green-100 text-green-800"
                  : adoption.status === "Ikke tilgængelig for adoption"
                    ? "bg-red-100 text-red-800"
                    : "bg-yellow-100 text-yellow-800"
              }`}>
              {adoption.status}
            </span>
          </li>
        ))}
      </ul>
    </section>
  );
}

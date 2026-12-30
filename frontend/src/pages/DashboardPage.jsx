import DashboardCard from "../components/DashboardCard.jsx";

// Samler indhold og placering for hvert dashboardkort.
// "to" er adressen, som hele kortet navigerer til.
const dashboardLinks = [
  {
    title: "Dyr",
    description: "Se alle dyr og registrer et nyt dyr.",
    to: "/dyreinternat",
    className: "md:col-start-1 md:row-start-1",
  },
  {
    title: "Adoptionsansøgninger",
    description: "Se alle ansøgninger.",
    to: "/adoptionsansøgninger",
    linkText: "Se alle ansøgninger",
    className: "md:col-start-2 md:row-start-1 md:row-span-3",
  },
  {
    title: "Kunder",
    description: "Se og registrer kunder.",
    to: "/kunder",
    className: "md:col-start-1 md:row-start-2",
  },
  {
    title: "Lokationer",
    description: "Se alle lokationer.",
    to: "/lokationer",
    className: "md:col-start-1 md:row-start-3",
  },
  {
    title: "Medarbejdere",
    description: "Se alle medarbejdere.",
    to: "/medarbejdere",
    className: "md:col-start-1 md:row-start-4",
  },
];

export default function DashboardPage() {
  return (
    <section>
      <h1>Dashboard</h1>
      <p>House of Cats administrationssystem.</p>

      {/* På små skærme står kortene i én kolonne. Fra md-størrelse bruges to kolonner og tre rækker. */}
      <div className="grid grid-cols-1 gap-4 md:grid-cols-2 md:grid-rows-[2fr_1fr_1fr_1fr]">
        {/* Går gennem alle dashboardLinks og opretter ét DashboardCard for hvert kort.
    {...item} sender kortets oplysninger videre som props, som er beskrevet ovenfors. */}
        {dashboardLinks.map((item) => (
          <DashboardCard key={item.to} {...item} />
        ))}
      </div>
    </section>
  );
}

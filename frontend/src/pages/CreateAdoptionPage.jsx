import Feedback from "../components/Feedback.jsx";

const requiredField = <span className="text-(--red)">*</span>;

function AdoptionForm() {
  return (
    <section className="md:grid md:grid-cols-[2fr_1fr] md:gap-4">
      <div>
        <div>
          <h1>Registrer adoption</h1>
        </div>
        <div className="container">
          <h2>Dyr</h2>
          <label htmlFor="animal">Vælg ønsket dyr {requiredField}</label>
          <input type="text" id="animal" placeholder="Indtast dyrets navn" className="inputField" />
        </div>
        <div className="container">
          <h2>Kunde</h2>
          <label htmlFor="customer">Kundens navn, email eller telefonnummer {requiredField}</label>
          <input type="text" id="customer" placeholder="Indtast kundens navn" className="inputField" />
          <div>
            <p>hvis kunden ikke allerede eksisterer </p>
            <button className="blackButton">Opret ny kunde</button>
          </div>
        </div>
        <div className="container">
          <h2>Pris {requiredField}</h2>
          <input type="number" placeholder="1000kr" className="inputField" />
        </div>
      </div>
      {/* sidebar */}
      <div className="container">
        <h2>Overblik</h2>
        <div className="divider">
          {/* valgt dyr får e på hvis der er flere */}
          <h3>Valgt dyr</h3>
          <ul>
            <li className="grid-cols-2 grid w-full border-l p-1 mb-1">
              <h4>Perle</h4>
              <p className="text-[#515663]">Hun</p>
              <p>Norsk skovkat</p>
              <p className="text-[#515663]">Kat</p>
            </li>
          </ul>
        </div>
        <div className="divider">
          <h3>Kunde</h3>
          <ul>
            <li>John Doe</li>
          </ul>
        </div>
        <div className="divider">
          <h3>Pris </h3>
          <p>2700kr</p>
        </div>
        <div className="flex gap-2">
          <button className="blackButton">Annuller</button>
          <button className="blackButton">Godkend adoption</button>
        </div>
        <Feedback type="error">adoption gik ikke igennem</Feedback>
      </div>
    </section>
  );
}

export default AdoptionForm;

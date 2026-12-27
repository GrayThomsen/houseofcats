function AdoptionForm() {
  return (
    <section className="grid grid-cols-2">
      <div>
        <div>
          <h1>Registrer adoption</h1>
        </div>
        <div className="relative bg-white rounded-lg outline outline-1 outline-offset-[-1px] outline-slate-200 overflow-hidden">
          <h2>Dyr</h2>
          Vælg ønsket dyr*
          <input type="text" placeholder="Indtast dyrets navn" />
        </div>
        <div>
          <h2>Kunde</h2>
          <button>eksisterende kunde</button>
          <button> opret ny kunde</button>
          Vælg ønsket kunde*
          <input type="text" placeholder="Indtast kundens navn" />
        </div>
        <div>Pris</div>
        <input type="number" placeholder="1000kr" />
      </div>
      {/* sidebar */}
      <div>
        <h2>Valgte dyr</h2>
        <ul>
          <li>Perle</li>
        </ul>
        <h2>Kunde</h2>
        <ul>
          <li>John Doe</li>
        </ul>
        <h2>Pris</h2>
        <p>2700kr</p>
        <button>Annuller</button>
        <button>Godkend adoption</button>
      </div>
    </section>
  );
}

export default AdoptionForm;

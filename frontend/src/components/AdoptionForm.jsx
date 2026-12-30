import Feedback from "./Feedback.jsx";
const inputField =
  "self-stretch h-11 px-2.5 py-1.25 bg-gray-50 rounded-lg outline-1 outline-Color  outline-slate-200  inline-flex justify-start items-center gap-2.5";

const buttonStyling =
  "min-w-28 px-3 py-1 bg-black rounded shadow-[0px_1px_2px_0px_rgba(0,0,0,0.10)] shadow-[0px_4px_4px_0px_rgba(0,0,0,0.09)] shadow-[0px_9px_6px_0px_rgba(0,0,0,0.05)] shadow-[0px_17px_7px_0px_rgba(0,0,0,0.01)] shadow-[0px_26px_7px_0px_rgba(0,0,0,0.00)] inline-flex justify-center items-center gap-2.5";

const buttonTextStyling = "text-white text-base font-extrabold font-['Gilroy']";

const box =
  "bg-white flex flex-col p-5 gap-2 rounded-lg outline-1 outline-slate-200 overflow-hidden mb-4";

const requiredField = <span className="text-red-500">*</span>;
function AdoptionForm() {
  return (
    <section className="bg-[#FBFCFD] md:grid md:grid-cols-[2fr_1fr] md:gap-4">
      <div>
        <div>
          <h1>Registrer adoption</h1>
        </div>
        <div className={box}>
          <h2>Dyr</h2>
          <label htmlFor="animal">Vælg ønsket dyr {requiredField}</label>
          <input
            type="text"
            id="animal"
            placeholder="Indtast dyrets navn"
            className={inputField}
          />
        </div>
        <div className={box}>
          <h2>Kunde</h2>
          <label htmlFor="customer">
            Kundens navn, email eller telefonnummer {requiredField}
          </label>
          <input
            type="text"
            id="customer"
            placeholder="Indtast kundens navn"
            className={inputField}
          />
          <div>
            <p>hvis kunden ikke allerede eksisterer </p>
            <button className={buttonStyling}>
              <span className={buttonTextStyling}>Opret ny kunde</span>
            </button>
          </div>
        </div>
        <div className={box}>
          <h2>Pris {requiredField}</h2>
          <input type="number" placeholder="1000kr" className={inputField} />
        </div>
      </div>
      {/* sidebar */}
      <div className={box}>
        <h2>Overblik</h2>
        <div className="border-b border-[#E2EDF3]">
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
        <div className="border-b border-[#E2EDF3]">
          <h3>Kunde</h3>
          <ul>
            <li>John Doe</li>
          </ul>
        </div>
        <div className="border-b border-[#E2EDF3]">
          <h3>Pris </h3>
          <p>2700kr</p>
        </div>
        <div className="flex gap-2">
          <button className={buttonStyling}>
            <span className={buttonTextStyling}>Annuller</span>
          </button>
          <button className={buttonStyling}>
            <span className={buttonTextStyling}>Gem ansøgning</span>
          </button>
          <button className={buttonStyling}>
            <span className={buttonTextStyling}>Godkend adoption</span>
          </button>
        </div>
        <Feedback type="error">adoption gik ikke igennem</Feedback>
      </div>
    </section>
  );
}

export default AdoptionForm;

import Feedback from "../components/Feedback.jsx";
import SearchBar from "../components/SearchBar.jsx";

const requiredField = <span className="text-(--red)">*</span>;

function AdoptionForm() {
  return (
    <section>
      <div>
        <h1>Registrer adoption</h1>
      </div>
      <div className="md:grid md:grid-cols-[2fr_1fr] md:gap-4">
        <div>
          <div className="container">
            <h2>Dyr</h2>
            <label htmlFor="animal">Vælg ønsket dyr {requiredField}</label>
            <div className="flex gap-2">
              <SearchBar placeholder="Indtast dyrets navn" />
              <button className="blackButton">Opret dyr</button>
            </div>
            {/* list over search items */}
            {/* dont map more than 10 animals at a time */}
            <ul className="flex max-h-50 flex-col gap-1 overflow-y-auto">
              <li className="cursor-pointer border-b border-slate-100 p-3 transition hover:bg-slate-50">
                <div className="flex items-center gap-3">
                  <div className="min-w-0 flex-1">
                    <div className="flex items-center justify-between gap-3">
                      <p className="truncate text-base font-semibold text-black">Jeppe</p>
                      <span className="shrink-0 rounded-full bg-slate-100 px-3 py-1 text-xs font-medium text-slate-600">Kat - Race</span>
                    </div>
                    <div className="mt-1 flex items-center gap-2 text-slate-500">
                      <span>Hun</span>
                      <span aria-hidden="true" className="size-1 rounded-full bg-slate-300" />
                      <span>ID 3</span>
                      <p className="truncate text-base font-semibold text-black">House of cats - Helsingør</p>
                    </div>
                  </div>
                </div>
              </li>
              <li className="cursor-pointer border-b border-slate-100 p-3 transition hover:bg-slate-50">
                <div className="flex items-center gap-3">
                  <div className="min-w-0 flex-1">
                    <div className="flex items-center justify-between gap-3">
                      <p className="truncate text-base font-semibold text-black">Jeppe</p>
                      <span className="shrink-0 rounded-full bg-slate-100 px-3 py-1 text-xs font-medium text-slate-600">Kat - Race</span>
                    </div>
                    <div className="mt-1 flex items-center gap-2 text-slate-500">
                      <span>Hun</span>
                      <span aria-hidden="true" className="size-1 rounded-full bg-slate-300" />
                      <span>ID 3</span>
                      <p className="truncate text-base font-semibold text-black">House of cats - Helsingør</p>
                    </div>
                  </div>
                </div>
              </li>
              <li className="cursor-pointer border-b border-slate-100 p-3 transition hover:bg-slate-50">
                <div className="flex items-center gap-3">
                  <div className="min-w-0 flex-1">
                    <div className="flex items-center justify-between gap-3">
                      <p className="truncate text-base font-semibold text-black">Jeppe</p>
                      <span className="shrink-0 rounded-full bg-slate-100 px-3 py-1 text-xs font-medium text-slate-600">Kat - Race</span>
                    </div>
                    <div className="mt-1 flex items-center gap-2 text-slate-500">
                      <span>Hun</span>
                      <span aria-hidden="true" className="size-1 rounded-full bg-slate-300" />
                      <span>ID 3</span>
                      <p className="truncate text-base font-semibold text-black">House of cats - Helsingør</p>
                    </div>
                  </div>
                </div>
              </li>
              <li className="cursor-pointer border-b border-slate-100 p-3 transition hover:bg-slate-50">
                <div className="flex items-center gap-3">
                  <div className="min-w-0 flex-1">
                    <div className="flex items-center justify-between gap-3">
                      <p className="truncate text-base font-semibold text-black">Jeppe</p>
                      <span className="shrink-0 rounded-full bg-slate-100 px-3 py-1 text-xs font-medium text-slate-600">Kat - Race</span>
                    </div>
                    <div className="mt-1 flex items-center gap-2 text-slate-500">
                      <span>Hun</span>
                      <span aria-hidden="true" className="size-1 rounded-full bg-slate-300" />
                      <span>ID 3</span>
                      <p className="truncate text-base font-semibold text-black">House of cats - Helsingør</p>
                    </div>
                  </div>
                </div>
              </li>
            </ul>
          </div>
          <div className="container">
            <h2>Kunde</h2>
            <label htmlFor="customer">Kundens navn, email eller telefonnummer {requiredField}</label>
            <input type="text" id="customer" placeholder="Indtast kundens navn" className="inputField" />

            <ul className="flex max-h-50 flex-col gap-1 overflow-y-auto">
              <li className="cursor-pointer border-b border-slate-100 p-3 transition hover:bg-slate-50">
                <div className="flex items-center gap-3">
                  <div className="min-w-0 flex-1">
                    <div className="flex items-center justify-between gap-3">
                      <p className="truncate text-base font-semibold text-black">Jeppe</p>
                      <span className="shrink-0 rounded-full bg-slate-100 px-3 py-1 text-xs font-medium text-slate-600">Kat - Race</span>
                    </div>
                    <div className="mt-1 flex items-center gap-2 text-slate-500">
                      <span>Hun</span>
                      <span aria-hidden="true" className="size-1 rounded-full bg-slate-300" />
                      <span>ID 3</span>
                      <p className="truncate text-base font-semibold text-black">House of cats - Helsingør</p>
                    </div>
                  </div>
                </div>
              </li>
              <li className="cursor-pointer border-b border-slate-100 p-3 transition hover:bg-slate-50">
                <div className="flex items-center gap-3">
                  <div className="min-w-0 flex-1">
                    <div className="flex items-center justify-between gap-3">
                      <p className="truncate text-base font-semibold text-black">Jeppe</p>
                      <span className="shrink-0 rounded-full bg-slate-100 px-3 py-1 text-xs font-medium text-slate-600">Kat - Race</span>
                    </div>
                    <div className="mt-1 flex items-center gap-2 text-slate-500">
                      <span>Hun</span>
                      <span aria-hidden="true" className="size-1 rounded-full bg-slate-300" />
                      <span>ID 3</span>
                      <p className="truncate text-base font-semibold text-black">House of cats - Helsingør</p>
                    </div>
                  </div>
                </div>
              </li>
              <li className="cursor-pointer border-b border-slate-100 p-3 transition hover:bg-slate-50">
                <div className="flex items-center gap-3">
                  <div className="min-w-0 flex-1">
                    <div className="flex items-center justify-between gap-3">
                      <p className="truncate text-base font-semibold text-black">Jeppe</p>
                      <span className="shrink-0 rounded-full bg-slate-100 px-3 py-1 text-xs font-medium text-slate-600">Kat - Race</span>
                    </div>
                    <div className="mt-1 flex items-center gap-2 text-slate-500">
                      <span>Hun</span>
                      <span aria-hidden="true" className="size-1 rounded-full bg-slate-300" />
                      <span>ID 3</span>
                      <p className="truncate text-base font-semibold text-black">House of cats - Helsingør</p>
                    </div>
                  </div>
                </div>
              </li>
              <li className="cursor-pointer border-b border-slate-100 p-3 transition hover:bg-slate-50">
                <div className="flex items-center gap-3">
                  <div className="min-w-0 flex-1">
                    <div className="flex items-center justify-between gap-3">
                      <p className="truncate text-base font-semibold text-black">Jeppe</p>
                      <span className="shrink-0 rounded-full bg-slate-100 px-3 py-1 text-xs font-medium text-slate-600">Kat - Race</span>
                    </div>
                    <div className="mt-1 flex items-center gap-2 text-slate-500">
                      <span>Hun</span>
                      <span aria-hidden="true" className="size-1 rounded-full bg-slate-300" />
                      <span>ID 3</span>
                      <p className="truncate text-base font-semibold text-black">House of cats - Helsingør</p>
                    </div>
                  </div>
                </div>
              </li>
            </ul>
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
              <li className="grid-cols-2 grid container w-full p-1 mb-1">
                <h4>Perle</h4>
                <p className="text-[#515663]">ID: 1</p>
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
      </div>
    </section>
  );
}

export default AdoptionForm;

import {useState} from "react";

export default function RescueSearch({initialSearch, onSearch}) {
  const [query, setQuery] = useState(initialSearch);

  const handleSubmit = (event) => {
    event.preventDefault();
    onSearch(query.trim());
  };

  return (
    <form
      role="search"
      onSubmit={handleSubmit}
      className="mb-6 flex flex-col gap-2 sm:flex-row"
    >
      <label htmlFor="rescue-search" className="sr-only">
        Søg efter navn, lokation eller dyreart
      </label>
      <input
        id="rescue-search"
        type="search"
        value={query}
        onChange={(event) => setQuery(event.target.value)}
        placeholder="Søg efter navn, lokation eller dyreart"
        className="w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm sm:max-w-md"
      />
      <button
        type="submit"
        className="rounded-lg border border-black bg-black px-4 py-2 text-white"
      >
        Søg
      </button>
    </form>
  );
}

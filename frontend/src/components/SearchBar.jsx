import {useId, useState} from "react";

export default function SearchBar({
  initialSearch = "",
  onSearch,
  label = "Søg",
  placeholder = "Søg...",
  submitLabel = "Søg",
}) {
  const [query, setQuery] = useState(initialSearch);
  const inputId = useId();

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
      <label htmlFor={inputId} className="sr-only">
        {label}
      </label>
      <input
        id={inputId}
        type="search"
        aria-label={label}
        value={query}
        onChange={(event) => setQuery(event.target.value)}
        placeholder={placeholder}
        className="w-full rounded-lg border border-slate-300 bg-white px-3 py-2 text-sm sm:max-w-md"
      />
      <button
        type="submit"
        aria-label={submitLabel}
        className="rounded-lg border border-black bg-black px-4 py-2 text-white"
      >
        {submitLabel}
      </button>
    </form>
  );
}

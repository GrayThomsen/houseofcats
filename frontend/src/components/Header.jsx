import { Link } from "react-router";

const linkClass = "px-3 py-2 text-sm underline-offset-4 hover:underline";

export default function Header() {
  return (
    <header className="divider">
      <div className="flex flex-col gap-3 items-center">
        <Link to="/" className="flex gap-3 items-center">
          <img src="/logo_cat_black.svg" alt="" className="h-9 w-9" />
          <span className="text-lg">House of Cats</span>
        </Link>

        <nav aria-label="Hovednavigation" className="flex flex-wrap gap-1">
          <Link to="/dyreinternat" className={linkClass}>
            Dyr
          </Link>
          <Link to="/adoptioner" className={linkClass}>
            Adoptioner
          </Link>
          <Link to="/kunder" className={linkClass}>
            Kunder
          </Link>
          <Link to="/lokationer" className={linkClass}>
            Lokationer
          </Link>
          <Link to="/medarbejdere" className={linkClass}>
            Medarbejdere
          </Link>
        </nav>
      </div>
    </header>
  );
}

import {Link} from "react-router";

export default function Button({to, children}) {
  return (
    <Link
      to={to}
      className="rounded-lg border border-black bg-black px-4 py-2 text-white underline-offset-4 hover:underline"
    >
      {children}
    </Link>
  );
}

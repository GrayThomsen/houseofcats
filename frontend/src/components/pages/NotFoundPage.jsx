import {Link, useLocation} from "react-router";

export default function NotFoundPage() {
  const {pathname} = useLocation();

  return (
    <section className="mx-auto flex max-w-xl flex-col items-center py-16 text-center">
      <span className="mb-4 rounded-full bg-[var(--yellow)] px-4 py-1 text-sm">
        404
      </span>
      <h1>Siden findes ikke</h1>
      <p className="mt-2 text-[var(--slate)]">
        Der blev ikke fundet en side på "{pathname}".
      </p>
      <Link
        to="/"
        className="mt-6 rounded-lg border border-black bg-black px-4 py-2 text-sm text-white underline-offset-4 hover:underline"
      >
        Tilbage til dashboard
      </Link>
    </section>
  );
}

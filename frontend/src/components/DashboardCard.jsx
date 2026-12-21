import { Link } from "react-router";

export default function DashboardCard({ title, description, to, className = "" }) {
  return (
    <Link to={to} className={`block h-full rounded-2xl border border-slate-300 p-6 ${className}`}>
      <h2>{title}</h2>
      <p>{description}</p>
    </Link>
  );
}

export default function Feedback({children, type}) {
  const icon = type === "error" ? "priority_high" : "check";
  const color = type === "error" ? "text-red-600" : "text-green-600";

  return (
    <div className={`flex ${color}`}>
      <span className="material-symbols-outlined">{icon}</span>
      <div className="justify-start text-base font-normal italic font-['Arial']">
        {children}
      </div>
    </div>
  );
}

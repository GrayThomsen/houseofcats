import {useEffect, useRef} from "react";

export default function ConfirmDialog({
  open,
  title,
  message,
  confirmText = "Bekræft",
  onConfirm,
  onCancel,
}) {
  // Komponenten modtager props ovenfor

  const dialogRef = useRef(null); // Først lig null, da HTML-elementet ikke er oprettet endnu. Vi bruger useRef til at referere til dialog-elementet.

  useEffect(() => {
    const dialog = dialogRef.current; // Når komponenten er renderet, vil dialogRef.current referere til dialog-elementet og gemmer det i en variabel.

    if (!dialog) return; // Hvis dialog-elementet ikke findes, gør vi ikke noget.

    if (open && !dialog.open) dialog.showModal(); // Hvis open er true og dialog-elementet ikke allerede er åbent, kalder vi showModal() for at åbne dialogen.
    if (!open && dialog.open) dialog.close(); // Hvis open er false og dialog-elementet er åbent, kalder vi close() for at lukke dialogen.
  }, [open]); // useEffect kører, når open ændres. Den åbner eller lukker dialogen baseret på værdien af open.

  return (
    <dialog
      ref={dialogRef} // Vi binder dialogRef til dialog-elementet, så vi kan referere til det senere.
      onCancel={(event) => {
        // Når brugeren trykker på Escape-tasten eller klikker udenfor dialogen, kaldes onCancel.
        event.preventDefault();
        onCancel();
      }}
      className="m-auto w-[calc(100%-2rem)] max-w-md rounded-2xl p-6 shadow-xl backdrop:bg-black/50"
    >
      <h2>{title}</h2>
      <p className="my-4">{message}</p>

      <div className="flex justify-end gap-3">
        <button
          type="button"
          onClick={onCancel}
          className="rounded-lg border px-4 py-2"
        >
          Annuller
        </button>
        <button
          type="button"
          onClick={onConfirm}
          className="rounded-lg bg-red-600 px-4 py-2 text-white"
        >
          {confirmText}
        </button>
      </div>
    </dialog>
  );
}

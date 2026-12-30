export default function Pagination({ page, totalPages, onPageChange, loading = false }) {
  if (totalPages <= 1) return null;

  return (
    <nav aria-label="Sidenavigation" className="mt-6 flex items-center justify-center gap-4">
      <button type="button" onClick={() => onPageChange(page - 1)} disabled={loading || page === 1} className="whiteButton">
        Forrige
      </button>
      <span className="text-sm">
        Side {page} af {totalPages}
      </span>
      <button type="button" onClick={() => onPageChange(page + 1)} disabled={loading || page >= totalPages} className="blackButton">
        Næste
      </button>
    </nav>
  );
}

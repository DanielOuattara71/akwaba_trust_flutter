import { ShieldCheck, ShieldAlert, CalendarDays, Blocks } from "lucide-react";

export default function BlockchainPanel({ selectedArtwork }) {
  if (!selectedArtwork) {
    return (
      <aside className="rounded-2xl border border-dashed border-slate-300 bg-white p-5 text-sm text-slate-500">
        Selectionnez une oeuvre pour afficher sa preuve blockchain.
      </aside>
    );
  }

  const isVerified = selectedArtwork.status === "Verifie";

  return (
    <aside className="rounded-2xl border border-slate-200 bg-white p-5 shadow-soft">
      <div className="mb-4 flex items-start justify-between gap-3">
        <div>
          <p className="text-xs font-semibold uppercase tracking-wide text-slate-500">
            Dossier blockchain
          </p>
          <h3 className="font-heading text-lg font-bold text-slate-900">
            {selectedArtwork.title}
          </h3>
        </div>
        <span
          className={`inline-flex items-center gap-2 rounded-full px-3 py-1 text-xs font-semibold ${
            isVerified
              ? "bg-emerald-100 text-emerald-700"
              : "bg-amber-100 text-amber-700"
          }`}
        >
          {isVerified ? (
            <ShieldCheck className="h-4 w-4" />
          ) : (
            <ShieldAlert className="h-4 w-4" />
          )}
          {selectedArtwork.status}
        </span>
      </div>

      <div className="space-y-3 text-sm text-slate-700">
        <InfoRow label="Transaction hash" value={selectedArtwork.blockchain.txHash} />
        <InfoRow label="Bloc" value={`#${selectedArtwork.blockchain.blockNumber}`} />
        <InfoRow label="Reseau" value={selectedArtwork.blockchain.network} />
        <InfoRow label="Smart contract" value={selectedArtwork.blockchain.smartContract} />
        <InfoRow label="Proprietaire actuel" value={selectedArtwork.owner} />
      </div>

      <div className="mt-5 space-y-2 rounded-xl bg-slate-50 p-3 text-xs text-slate-600">
        <p className="inline-flex items-center gap-2">
          <CalendarDays className="h-4 w-4" /> Horodatage: {selectedArtwork.blockchain.timestamp}
        </p>
        <p className="inline-flex items-center gap-2">
          <Blocks className="h-4 w-4" /> Etape suivante suggeree: audit photo IA + verification terrain
        </p>
      </div>
    </aside>
  );
}

function InfoRow({ label, value }) {
  return (
    <div className="flex items-center justify-between gap-3 border-b border-slate-100 pb-2">
      <span className="text-slate-500">{label}</span>
      <span className="font-mono text-xs text-slate-900">{value}</span>
    </div>
  );
}

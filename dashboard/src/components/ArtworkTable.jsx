import { AlertTriangle, CheckCircle2, Landmark, Search } from "lucide-react";

const statusStyles = {
  Verifie: "bg-emerald-100 text-emerald-700",
  "A auditer": "bg-amber-100 text-amber-700",
  Litige: "bg-red-100 text-red-700",
};

const riskIcon = {
  Faible: CheckCircle2,
  Moyen: Search,
  Eleve: AlertTriangle,
};

export default function ArtworkTable({ artworks, onSelect }) {
  return (
    <div className="rounded-2xl border border-slate-200 bg-white shadow-soft">
      <div className="overflow-x-auto">
        <table className="min-w-full text-sm">
          <thead className="bg-slate-100 text-left text-slate-600">
            <tr>
              <th className="px-4 py-3 font-semibold">Oeuvre</th>
              <th className="px-4 py-3 font-semibold">Categorie</th>
              <th className="px-4 py-3 font-semibold">Localisation</th>
              <th className="px-4 py-3 font-semibold">Statut</th>
              <th className="px-4 py-3 font-semibold">Risque</th>
              <th className="px-4 py-3 font-semibold">Action</th>
            </tr>
          </thead>
          <tbody>
            {artworks.map((art) => {
              const RiskIcon = riskIcon[art.riskLevel] ?? Landmark;
              return (
                <tr key={art.id} className="border-t border-slate-100 text-slate-700">
                  <td className="px-4 py-3">
                    <p className="font-semibold text-slate-900">{art.title}</p>
                    <p className="text-xs text-slate-500">ID: {art.id}</p>
                  </td>
                  <td className="px-4 py-3">{art.category}</td>
                  <td className="px-4 py-3">{art.location}</td>
                  <td className="px-4 py-3">
                    <span
                      className={`rounded-full px-2 py-1 text-xs font-semibold ${
                        statusStyles[art.status] ?? "bg-slate-100 text-slate-700"
                      }`}
                    >
                      {art.status}
                    </span>
                  </td>
                  <td className="px-4 py-3">
                    <span className="inline-flex items-center gap-2">
                      <RiskIcon className="h-4 w-4" />
                      {art.riskLevel}
                    </span>
                  </td>
                  <td className="px-4 py-3">
                    <button
                      onClick={() => onSelect(art)}
                      className="rounded-lg border border-brand-200 px-3 py-1 text-xs font-semibold text-brand-700 hover:bg-brand-50"
                    >
                      Voir blockchain
                    </button>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
    </div>
  );
}

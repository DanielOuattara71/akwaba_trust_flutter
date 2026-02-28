import { useMemo, useState } from "react";
import {
  BarChart3,
  Filter,
  Landmark,
  Plus,
  Search,
  ShieldCheck,
  Sparkles,
} from "lucide-react";
import ArtworkTable from "./components/ArtworkTable";
import BlockchainPanel from "./components/BlockchainPanel";
import ThemeBrief from "./components/ThemeBrief";
import { DEFAULT_ARTWORKS } from "./data/seed";

const STORAGE_KEY = "ci-tourism-artworks-v1";

function loadInitialArtworks() {
  const saved = localStorage.getItem(STORAGE_KEY);
  if (!saved) {
    return DEFAULT_ARTWORKS;
  }

  try {
    const parsed = JSON.parse(saved);
    return Array.isArray(parsed) && parsed.length ? parsed : DEFAULT_ARTWORKS;
  } catch {
    return DEFAULT_ARTWORKS;
  }
}

export default function App() {
  const [artworks, setArtworks] = useState(loadInitialArtworks);
  const [selectedArtwork, setSelectedArtwork] = useState(artworks[0]);
  const [query, setQuery] = useState("");
  const [riskFilter, setRiskFilter] = useState("Tous");
  const [formData, setFormData] = useState({
    title: "",
    category: "",
    location: "",
    owner: "",
    year: "",
    riskLevel: "Moyen",
    status: "A auditer",
  });

  const filtered = useMemo(() => {
    return artworks.filter((art) => {
      const matchesQuery =
        art.title.toLowerCase().includes(query.toLowerCase()) ||
        art.id.toLowerCase().includes(query.toLowerCase()) ||
        art.location.toLowerCase().includes(query.toLowerCase());
      const matchesRisk = riskFilter === "Tous" || art.riskLevel === riskFilter;
      return matchesQuery && matchesRisk;
    });
  }, [artworks, query, riskFilter]);

  const stats = useMemo(() => {
    const verified = artworks.filter((art) => art.status === "Verifie").length;
    const highRisk = artworks.filter((art) => art.riskLevel === "Eleve").length;
    return {
      total: artworks.length,
      verified,
      highRisk,
      pending: artworks.length - verified,
    };
  }, [artworks]);

  const persist = (next) => {
    setArtworks(next);
    localStorage.setItem(STORAGE_KEY, JSON.stringify(next));
  };

  const handleInput = (event) => {
    const { name, value } = event.target;
    setFormData((prev) => ({ ...prev, [name]: value }));
  };

  const handleAddArtwork = (event) => {
    event.preventDefault();
    if (!formData.title || !formData.category || !formData.location || !formData.owner) {
      return;
    }

    const id = `ART-${String(artworks.length + 1).padStart(3, "0")}`;
    const now = new Date();
    const txSeed = Math.random().toString(16).slice(2, 10);
    const block = 1289000 + Math.floor(Math.random() * 2000);

    const newItem = {
      id,
      ...formData,
      blockchain: {
        txHash: `0x${txSeed}...${Math.random().toString(16).slice(2, 6)}`,
        blockNumber: block,
        network: "Polygon",
        timestamp: now.toLocaleString("fr-FR"),
        smartContract: "0x8D1...B37",
      },
    };

    const next = [newItem, ...artworks];
    persist(next);
    setSelectedArtwork(newItem);
    setFormData({
      title: "",
      category: "",
      location: "",
      owner: "",
      year: "",
      riskLevel: "Moyen",
      status: "A auditer",
    });
  };

  return (
    <div className="min-h-screen bg-hero-glow px-4 py-8 md:px-8">
      <main className="mx-auto max-w-7xl space-y-6">
        <header className="relative overflow-hidden rounded-3xl border border-brand-200 bg-gradient-to-r from-brand-800 to-brand-600 p-6 text-white shadow-soft">
          <div className="absolute -right-12 -top-12 h-44 w-44 rounded-full bg-white/10 blur-2xl" />
          <div className="absolute -bottom-16 right-32 h-52 w-52 rounded-full bg-accent-500/20 blur-2xl" />
          <div className="relative flex flex-wrap items-center justify-between gap-4">
            <div>
              <p className="mb-2 inline-flex items-center gap-2 rounded-full border border-white/20 bg-white/10 px-3 py-1 text-xs font-semibold">
                <Sparkles className="h-4 w-4" /> HACKATHON CI - Tourism Traceability
              </p>
              <h1 className="font-heading text-2xl font-extrabold md:text-3xl">
                Dashboard data-driven & blockchain pour les oeuvres culturelles
              </h1>
              <p className="mt-2 max-w-3xl text-sm text-brand-50">
                Suivre les oeuvres importantes, verifier leur authenticite et securiser leur historique de
                provenance pour renforcer l'attractivite du tourisme culturel ivoirien.
              </p>
            </div>
          </div>
        </header>

        <ThemeBrief />

        <section className="grid gap-4 md:grid-cols-2 xl:grid-cols-4">
          <StatCard title="Oeuvres enregistrees" value={stats.total} icon={Landmark} tone="brand" />
          <StatCard title="Certifiees" value={stats.verified} icon={ShieldCheck} tone="emerald" />
          <StatCard title="A auditer" value={stats.pending} icon={Filter} tone="amber" />
          <StatCard title="Risque eleve" value={stats.highRisk} icon={BarChart3} tone="rose" />
        </section>

        <section className="grid gap-6 xl:grid-cols-[1.8fr,1fr]">
          <div className="space-y-6">
            <div className="rounded-2xl border border-slate-200 bg-white p-5 shadow-soft">
              <div className="mb-4 flex flex-wrap items-center justify-between gap-3">
                <h2 className="font-heading text-xl font-bold text-slate-900">Registre des oeuvres</h2>
                <div className="flex flex-wrap items-center gap-2">
                  <label className="relative">
                    <Search className="pointer-events-none absolute left-2 top-2.5 h-4 w-4 text-slate-400" />
                    <input
                      value={query}
                      onChange={(e) => setQuery(e.target.value)}
                      placeholder="Rechercher titre, ID, ville"
                      className="rounded-lg border border-slate-300 py-2 pl-8 pr-3 text-sm outline-none ring-brand-200 focus:ring"
                    />
                  </label>
                  <select
                    value={riskFilter}
                    onChange={(e) => setRiskFilter(e.target.value)}
                    className="rounded-lg border border-slate-300 px-3 py-2 text-sm outline-none ring-brand-200 focus:ring"
                  >
                    <option>Tous</option>
                    <option>Faible</option>
                    <option>Moyen</option>
                    <option>Eleve</option>
                  </select>
                </div>
              </div>

              <ArtworkTable artworks={filtered} onSelect={setSelectedArtwork} />
            </div>

            <form
              onSubmit={handleAddArtwork}
              className="rounded-2xl border border-slate-200 bg-white p-5 shadow-soft"
            >
              <h2 className="mb-4 font-heading text-xl font-bold text-slate-900">
                Enregistrer une nouvelle oeuvre
              </h2>
              <div className="grid gap-3 md:grid-cols-2">
                <Field label="Titre" name="title" value={formData.title} onChange={handleInput} required />
                <Field
                  label="Categorie"
                  name="category"
                  value={formData.category}
                  onChange={handleInput}
                  required
                />
                <Field
                  label="Localisation"
                  name="location"
                  value={formData.location}
                  onChange={handleInput}
                  required
                />
                <Field label="Proprietaire" name="owner" value={formData.owner} onChange={handleInput} required />
                <Field label="Annee" name="year" value={formData.year} onChange={handleInput} />
                <SelectField
                  label="Niveau de risque"
                  name="riskLevel"
                  value={formData.riskLevel}
                  onChange={handleInput}
                  options={["Faible", "Moyen", "Eleve"]}
                />
                <SelectField
                  label="Statut"
                  name="status"
                  value={formData.status}
                  onChange={handleInput}
                  options={["A auditer", "Verifie", "Litige"]}
                />
              </div>

              <button
                type="submit"
                className="mt-4 inline-flex items-center gap-2 rounded-xl bg-brand-600 px-4 py-2 text-sm font-semibold text-white hover:bg-brand-700"
              >
                <Plus className="h-4 w-4" /> Enregistrer et ancrer (simulation)
              </button>
            </form>
          </div>

          <BlockchainPanel selectedArtwork={selectedArtwork} />
        </section>
      </main>
    </div>
  );
}

function StatCard({ title, value, icon: Icon, tone }) {
  const toneClass = {
    brand: "bg-brand-100 text-brand-700",
    emerald: "bg-emerald-100 text-emerald-700",
    amber: "bg-amber-100 text-amber-700",
    rose: "bg-rose-100 text-rose-700",
  };

  return (
    <article className="rounded-2xl border border-slate-200 bg-white p-4 shadow-soft">
      <div className="flex items-center justify-between">
        <p className="text-sm font-semibold text-slate-600">{title}</p>
        <span className={`rounded-lg p-2 ${toneClass[tone]}`}>
          <Icon className="h-4 w-4" />
        </span>
      </div>
      <p className="mt-3 font-heading text-2xl font-bold text-slate-900">{value}</p>
    </article>
  );
}

function Field({ label, ...props }) {
  return (
    <label className="space-y-1 text-sm">
      <span className="font-medium text-slate-600">{label}</span>
      <input
        {...props}
        className="w-full rounded-lg border border-slate-300 px-3 py-2 outline-none ring-brand-200 focus:ring"
      />
    </label>
  );
}

function SelectField({ label, options, ...props }) {
  return (
    <label className="space-y-1 text-sm">
      <span className="font-medium text-slate-600">{label}</span>
      <select
        {...props}
        className="w-full rounded-lg border border-slate-300 px-3 py-2 outline-none ring-brand-200 focus:ring"
      >
        {options.map((option) => (
          <option key={option}>{option}</option>
        ))}
      </select>
    </label>
  );
}

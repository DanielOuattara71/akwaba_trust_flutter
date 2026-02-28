import { KEYWORDS } from "../data/seed";

export default function ThemeBrief() {
  return (
    <section className="rounded-2xl border border-slate-200 bg-white p-5 shadow-soft">
      <h2 className="font-heading text-xl font-bold text-slate-900">Comprendre le theme du hackathon</h2>
      <p className="mt-3 text-sm text-slate-700">
        L'objectif est de rendre le patrimoine culturel ivoirien plus visible, plus fiable et plus attractif.
        L'application combine l'analyse des donnees (Big Data + IA) pour orienter les decisions,
        puis la blockchain pour garantir une trace verifiable des oeuvres.
      </p>
      <div className="mt-4 grid gap-3 md:grid-cols-2">
        {KEYWORDS.map((item) => (
          <article key={item.word} className="rounded-xl border border-slate-200 bg-slate-50 p-3">
            <h3 className="font-semibold text-slate-900">{item.word}</h3>
            <p className="mt-1 text-xs text-slate-600">{item.explanation}</p>
          </article>
        ))}
      </div>
    </section>
  );
}

export const DEFAULT_ARTWORKS = [
  {
    id: "ART-001",
    title: "Masque Goli de Bouake",
    category: "Art rituel",
    location: "Bouake",
    owner: "Musee des Civilisations d'Abidjan",
    year: "1948",
    riskLevel: "Moyen",
    status: "Verifie",
    blockchain: {
      txHash: "0xa1f9...9cc7",
      blockNumber: 1289402,
      network: "Polygon",
      timestamp: "2026-01-18 14:28",
      smartContract: "0x8D1...B37",
    },
  },
  {
    id: "ART-002",
    title: "Statuette Senoufo",
    category: "Sculpture",
    location: "Korhogo",
    owner: "Cooperative Katiola Heritage",
    year: "1962",
    riskLevel: "Eleve",
    status: "A auditer",
    blockchain: {
      txHash: "0xb9c3...12fa",
      blockNumber: 1289610,
      network: "Polygon",
      timestamp: "2026-02-04 09:11",
      smartContract: "0x8D1...B37",
    },
  },
  {
    id: "ART-003",
    title: "Pagnes Baoule anciens",
    category: "Textile",
    location: "Yamoussoukro",
    owner: "Maison des Arts Baoule",
    year: "1930",
    riskLevel: "Faible",
    status: "Verifie",
    blockchain: {
      txHash: "0xc5d6...b770",
      blockNumber: 1289772,
      network: "Polygon",
      timestamp: "2026-02-10 17:42",
      smartContract: "0x8D1...B37",
    },
  },
];

export const KEYWORDS = [
  {
    word: "Data-driven",
    explanation:
      "Pilotage par la donnee: chaque decision (promotion, audit, priorite de protection) s'appuie sur des indicateurs mesurables.",
  },
  {
    word: "Big Data",
    explanation:
      "Collecte et analyse de volumes importants: flux de visiteurs, transactions, historiques d'oeuvres, signaux de fraude.",
  },
  {
    word: "IA",
    explanation:
      "Modeles pour detecter les anomalies (doublons suspects, faux certificats, mouvements incoherents) et produire des recommandations.",
  },
  {
    word: "Blockchain",
    explanation:
      "Registre infalsifiable qui trace l'historique d'une oeuvre (creation, transfert, verification), avec preuve horodatee.",
  },
  {
    word: "Tracabilite",
    explanation:
      "Capacite a remonter l'origine et toutes les etapes de vie d'une oeuvre: proprietaire, lieu, controle, exposition.",
  },
  {
    word: "Contrefacon",
    explanation:
      "Copie illegitime d'une oeuvre ou de son certificat. Le systeme vise a rendre cette fraude detectable rapidement.",
  },
];

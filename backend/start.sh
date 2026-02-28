#!/bin/bash

echo "🚀 Démarrage de Akwaba Trust Backend..."

# Vérifier si Python est installé
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 n'est pas installé. Veuillez installer Python 3.8+"
    exit 1
fi

# Vérifier si PostgreSQL est installé (optionnel pour le développement)
echo "📦 Vérification des dépendances..."

# Installer les dépendances Python
echo "📥 Installation des dépendances Python..."
pip install -r requirements.txt

# Créer le fichier .env s'il n'existe pas
if [ ! -f .env ]; then
    echo "⚙️ Création du fichier .env..."
    cp .env.example .env
    echo "✅ Fichier .env créé. Veuillez le configurer avec vos informations de base de données."
fi

# Démarrer le serveur
echo "🌐 Démarrage du serveur API sur http://localhost:8000"
echo "📚 Documentation disponible sur http://localhost:8000/docs"
echo "🔍 ReDoc disponible sur http://localhost:8000/redoc"
echo ""
echo "Pour arrêter le serveur, appuyez sur Ctrl+C"
echo ""

uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

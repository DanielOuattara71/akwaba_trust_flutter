@echo off
echo 🚀 Démarrage de Akwaba Trust Backend...

REM Vérifier si Python est installé
python --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Python n'est pas installé. Veuillez installer Python 3.8+
    pause
    exit /b 1
)

echo 📦 Vérification des dépendances...

REM Installer les dépendances Python
echo 📥 Installation des dépendances Python...
pip install -r requirements.txt

REM Créer le fichier .env s'il n'existe pas
if not exist .env (
    echo ⚙️ Création du fichier .env...
    copy .env.example .env
    echo ✅ Fichier .env créé. Veuillez le configurer avec vos informations de base de données.
)

REM Démarrer le serveur
echo 🌐 Démarrage du serveur API sur http://localhost:8000
echo 📚 Documentation disponible sur http://localhost:8000/docs
echo 🔍 ReDoc disponible sur http://localhost:8000/redoc
echo.
echo Pour arrêter le serveur, appuyez sur Ctrl+C
echo.

uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

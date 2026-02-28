# Akwaba Trust Backend API

Backend Python pour l'application mobile de tourisme patrimonial africain.

## Installation

```bash
# Créer un environnement virtuel
python -m venv venv

# Activer l'environnement
# Windows:
venv\Scripts\activate
# Mac/Linux:
source venv/bin/activate

# Installer les dépendances
pip install -r requirements.txt
```

## Configuration

Créer un fichier `.env` à la racine:

```env
DATABASE_URL=postgresql://user:password@localhost:5432/akwaba_trust
SECRET_KEY=votre-secret-key-super-securise
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30

# Configuration Redis (optionnel)
REDIS_URL=redis://localhost:6379

# Configuration Web3 (blockchain)
WEB3_PROVIDER_URL=https://mainnet.infura.io/v3/YOUR_PROJECT_ID
CONTRACT_ADDRESS=0x...
```

## Lancement

```bash
# Démarrer le serveur de développement
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# Documentation API disponible sur:
# http://localhost:8000/docs
```

## Structure du projet

```
backend/
├── app/
│   ├── __init__.py
│   ├── main.py                 # Application FastAPI
│   ├── config.py              # Configuration
│   ├── database.py            # Connexion BDD
│   ├── models/                # Modèles SQLAlchemy
│   ├── schemas/               # Schémas Pydantic
│   ├── api/                   # Routes API
│   ├── services/              # Logique métier
│   ├── utils/                 # Utilitaires
│   └── tests/                 # Tests
├── alembic/                   # Migrations BDD
├── requirements.txt
└── README.md
```

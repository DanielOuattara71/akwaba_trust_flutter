# 🌍 Akwaba Trust Backend API

Backend Python complet pour l'application mobile de tourisme patrimonial africain Akwaba Trust.

## 🎯 Objectif

Rendre le tourisme ivoirien plus attractif tout en luttant contre la fraude et les contrefaçons qui minent le secteur grâce à :
- **Authentification sécurisée** avec JWT
- **Système de vérification blockchain** pour les œuvres d'art
- **Économie de tokens** pour récompenser les utilisateurs
- **Gestion complète** des destinations et artisans
- **API RESTful** moderne avec FastAPI

## 🚀 Démarrage Rapide

### Prérequis
- Python 3.8+
- PostgreSQL (optionnel pour développement)
- Git

### Installation

```bash
# Cloner le projet
git clone <repository-url>
cd akwaba_trust_flutter (2)/backend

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

### Configuration

```bash
# Copier le fichier d'exemple
cp .env.example .env

# Éditer .env avec vos configurations
DATABASE_URL=postgresql://user:password@localhost:5432/akwaba_trust
SECRET_KEY=votre-secret-key-super-securise
```

### Démarrage

```bash
# Windows
start.bat

# Mac/Linux
./start.sh

# Ou manuellement
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

## 📚 Documentation API

Une fois le serveur démarré :
- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc
- **OpenAPI JSON**: http://localhost:8000/openapi.json

## 🏗️ Architecture

### Structure du Projet
```
backend/
├── app/
│   ├── __init__.py
│   ├── main.py                 # Application FastAPI
│   ├── config.py              # Configuration
│   ├── database.py            # Connexion BDD
│   ├── models/                # Modèles SQLAlchemy
│   │   └── __init__.py       # User, Destination, Oeuvre, etc.
│   ├── schemas/               # Schémas Pydantic
│   │   └── __init__.py       # Validation des données
│   ├── api/                   # Routes API
│   │   ├── auth.py           # Authentification
│   │   ├── destinations.py   # Destinations
│   │   ├── oeuvres.py        # Œuvres d'art
│   │   └── tokens.py         # Économie de tokens
│   ├── services/              # Logique métier
│   │   ├── auth_service.py   # Service auth
│   │   ├── destination_service.py
│   │   ├── verification_service.py
│   │   └── token_service.py
│   └── utils/                 # Utilitaires
├── alembic/                   # Migrations BDD
├── uploads/                   # Fichiers uploadés
├── requirements.txt
├── .env.example
├── start.bat / start.sh
└── README.md
```

## 🔧 Fonctionnalités

### 🔐 Authentification & Sécurité
- **JWT Tokens** pour l'authentification
- **Rôles utilisateurs**: Touriste, Artisan, Admin
- **Hashage mots de passe** avec bcrypt
- **CORS configuré** pour le frontend

### 🗺️ Gestion des Destinations
- **CRUD complet** pour les destinations
- **Recherche géolocalisée** (nearby)
- **Filtres par catégorie/région**
- **Système d'avis et notations**
- **Upload d'images**

### 🎨 Œuvres d'Art & Artisans
- **Gestion des œuvres** par artisans
- **Hash blockchain** pour authenticité
- **Système de scan** et vérification
- **QR codes** pour chaque œuvre

### 💰 Économie de Tokens
- **Gains de tokens**: visites, avis, vérifications
- **Dépenses**: accès premium, réservations
- **Historique complet** des transactions
- **Solde en temps réel**

### 📱 API Endpoints

#### Authentification
- `POST /api/v1/auth/register` - Inscription
- `POST /api/v1/auth/login` - Connexion
- `GET /api/v1/auth/me` - Profil utilisateur
- `POST /api/v1/auth/logout` - Déconnexion

#### Destinations
- `GET /api/v1/destinations` - Liste avec filtres
- `GET /api/v1/destinations/{id}` - Détails
- `POST /api/v1/destinations/{id}/reviews` - Ajouter avis
- `POST /api/v1/destinations/{id}/visit` - Marquer visite

#### Œuvres
- `GET /api/v1/oeuvres` - Liste des œuvres
- `POST /api/v1/oeuvres/{id}/verify` - Vérifier œuvre
- `POST /api/v1/oeuvres/{id}/scan` - Scanner avec image

#### Tokens
- `GET /api/v1/tokens/balance` - Solde
- `GET /api/v1/tokens/transactions` - Historique
- `POST /api/v1/tokens/spend` - Dépenser tokens

## 🗄️ Base de Données

### Modèles Principaux
- **User**: Utilisateurs avec rôles et tokens
- **Destination**: Lieux touristiques avec géolocalisation
- **Oeuvre**: Œuvres d'art avec hash blockchain
- **Verification**: Historique des vérifications
- **TokenTransaction**: Économie de tokens

### Migrations
```bash
# Créer une migration
alembic revision --autogenerate -m "Description"

# Appliquer les migrations
alembic upgrade head

# Annuler une migration
alembic downgrade -1
```

## 🔗 Connexion Frontend-Backend

### Configuration Flutter
```dart
// lib/services/api_service.dart
static const String _baseUrl = 'http://localhost:8000/api/v1';
```

### Services Connectés
- **AuthService**: Gestion authentification
- **ApiService**: Requêtes HTTP avec Dio
- **Modèles**: Sérialisation JSON avec json_annotation

## 🧪 Tests

```bash
# Lancer les tests
pytest

# Tests avec couverture
pytest --cov=app

# Tests spécifiques
pytest tests/test_auth.py
```

## 🚀 Déploiement

### Docker
```bash
# Build
docker build -t akwaba-trust-backend .

# Run
docker run -p 8000:8000 akwaba-trust-backend
```

### Production
- Utiliser **PostgreSQL** en production
- Configurer **HTTPS** avec certificat SSL
- Utiliser **Redis** pour le cache
- Configurer **monitoring** avec logs

## 🤝 Contribution

1. Fork le projet
2. Créer une branche feature
3. Commit les changements
4. Push vers la branche
5. Créer une Pull Request

## 📝 Notes

- Le backend utilise **SQLAlchemy** pour la base de données
- **FastAPI** pour l'API REST avec documentation automatique
- **Alembic** pour les migrations de base de données
- **Pydantic** pour la validation des données
- **JWT** pour l'authentification stateless

## 🐛 Dépannage

### Problèmes Communs
- **Erreur de connexion BDD**: Vérifier DATABASE_URL dans .env
- **Token invalide**: Vérifier SECRET_KEY
- **CORS errors**: Ajouter l'origine du frontend dans ALLOWED_ORIGINS
- **Permissions**: Vérifier que l'utilisateur a les bons rôles

### Logs
```bash
# Logs en temps réel
uvicorn app.main:app --reload --log-level debug

# Logs de base de données
# Configurer logging dans alembic.ini
```

## 📞 Support

Pour toute question ou problème :
- Créer une issue sur GitHub
- Contacter l'équipe de développement
- Consulter la documentation API

---

**🌍 Akwaba Trust - Promotion du tourisme patrimonial africain**

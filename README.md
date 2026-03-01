# 🌍 Akwaba Trust - Application de Tourisme Patrimonial Africain

Une application mobile Flutter complète avec backend FastAPI pour promouvoir le tourisme ivoirien tout en luttant contre la fraude et les contrefaçons.

## 🎯 Objectif

Rendre le tourisme ivoirien plus attractif tout en luttant contre la fraude et les contrefaçons qui minent le secteur grâce à :
- **Authentification sécurisée** avec JWT
- **Système de vérification blockchain** pour les œuvres d'art
- **Économie de tokens** pour récompenser les utilisateurs
- **Gestion complète** des destinations et artisans
- **API RESTful** moderne avec FastAPI

## 🏗️ Architecture du Projet

```
akwaba_trust_flutter/
├── 📱 Frontend Flutter
│   ├── lib/
│   │   ├── main.dart                 # Point d'entrée
│   │   ├── theme/                   # Thème et couleurs
│   │   ├── screens/                 # Écrans de l'application
│   │   ├── widgets/                 # Widgets réutilisables
│   │   ├── models/                  # Modèles de données
│   │   └── services/                # Services API
│   ├── pubspec.yaml                # Dépendances Flutter
│   └── web/                       # Configuration web
│
└── 🖥️ Backend Python
    ├── app/
    │   ├── main.py                 # Application FastAPI
    │   ├── config.py               # Configuration
    │   ├── database.py             # Connexion BDD
    │   ├── models/                 # Modèles SQLAlchemy
    │   ├── schemas/                # Schémas Pydantic
    │   ├── api/                    # Routes API
    │   └── services/               # Logique métier
    ├── requirements.txt             # Dépendances Python
    ├── alembic/                 # Migrations BDD
    └── README_COMPLET.md         # Documentation complète
```

## 🚀 Démarrage Rapide

### Prérequis
- **Flutter 3.0+**
- **Python 3.8+**
- **Node.js 16+** (pour Flutter web)
- **Git**

### Installation et Démarrage

```bash
# 1. Cloner le projet
git clone https://github.com/VOTRE_USERNAME/akwaba_trust_flutter.git
cd akwaba_trust_flutter

# 2. Installer les dépendances Flutter
cd akwaba_trust
flutter pub get

# 3. Démarrer le backend
cd backend
pip install -r requirements.txt
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# 4. Démarrer le frontend
cd akwaba_trust
flutter run -d chrome --web-port=3000
```

### Comptes de test seedés automatiquement au premier lancement backend
- `alex@akwaba.app` / `Password123!` (touriste)
- `artisan@akwaba.app` / `Password123!` (artisan)
- `admin@akwaba.app` / `Password123!` (admin)

## 📱 Fonctionnalités Frontend

### ✅ Implémentées
- **🏠 Navigation** complète avec bottom navigation
- **🎨 Design System** moderne avec Google Fonts
- **📱 Écrans** : Home, Profile, Scanner, Map, Favorites
- **🔐 Authentification** avec JWT et state management
- **🌐 Appels API** avec Dio et gestion d'erreurs
- **📊 Widgets** réutilisables et thématiques

### 🔌 Connexion Backend
- **ApiService** : Client HTTP avec authentification
- **Endpoints** : `/api/v1/destinations`, `/api/v1/live-pulse`
- **Modèles** : Sérialisation JSON avec json_annotation
- **Gestion d'état** : Provider et ChangeNotifier

## 🖥️ Fonctionnalités Backend

### ✅ Implémentées
- **🚀 FastAPI** avec documentation automatique
- **🔐 JWT Auth** avec rôles (Touriste/Artisan/Admin)
- **📊 CRUD** complet pour destinations et œuvres
- **⛓️ Blockchain** simulation pour vérification
- **💰 Économie** de tokens avec transactions
- **🗄️ CORS** configuré pour frontend

### 📚 Documentation API
- **Swagger UI** : `http://localhost:8000/docs`
- **ReDoc** : `http://localhost:8000/redoc`
- **OpenAPI** : `http://localhost:8000/openapi.json`

## 🎨 Technologies Utilisées

### Frontend Flutter
- **flutter** : Framework UI multi-plateforme
- **google_fonts** : Typographie moderne
- **dio** : Client HTTP avec interceptors
- **provider** : State management
- **cached_network_image** : Cache d'images
- **goole_maps_flutter** : Cartes et géolocalisation

### Backend Python
- **fastapi** : API REST moderne
- **sqlalchemy** : ORM base de données
- **pydantic** : Validation des données
- **alembic** : Migrations database
- **python-jose** : Tokens JWT
- **uvicorn** : Serveur ASGI

## 🌍 Données Réelles

### Destinations Ivoiriennes
- **Basilique Saint-Paul** : Plus ancienne église (5.6607, -4.0265)
- **Parc National de Taï** : Plus grand parc d'Afrique de l'Ouest
- **Marché de Grand-Bassam** : Artisans et produits locaux
- **Forêt Classée** : Patrimoine naturel protégé

## 🔧 Configuration

### Variables d'Environnement
```bash
# Backend (.env)
DATABASE_URL=postgresql://user:password@localhost:5432/akwaba_trust
SECRET_KEY=votre-secret-key-super-securise
ACCESS_TOKEN_EXPIRE_MINUTES=30
ALLOWED_ORIGINS=http://localhost:3000

# Frontend (lib/services/api_service.dart)
static const String _baseUrl = 'http://localhost:8000/api/v1';
```

## 🧪 Tests et Qualité

### Tests Flutter
```bash
flutter test
flutter analyze
```

### Tests Backend
```bash
pytest
pytest --cov=app
```

### Linting
```bash
# Flutter
flutter analyze --fatal-infos

# Python
flake8 app/
black app/
```

## 🚀 Déploiement

### Développement
```bash
# Frontend
flutter run -d chrome --web-port=3000

# Backend
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### Production
```bash
# Build Flutter
flutter build web

# Build Docker
docker build -t akwaba-trust-frontend .
docker build -t akwaba-trust-backend ./backend

# Docker Compose
docker-compose up -d
```

## 🤝 Contribution

### Guidelines
1. **Forker** le projet
2. **Créer** une branche `feature/nom-fonctionnalite`
3. **Committre** avec messages clairs
4. **Pusher** vers votre fork
5. **Créer** une Pull Request

### Standards de Code
- **Flutter** : Suivre les guidelines Flutter/Dart
- **Python** : Style PEP 8, typage avec mypy
- **Commits** : Messages en français au présent

### Structure des Branches
- `main` : Production stable
- `develop` : Développement en cours
- `feature/*` : Nouvelles fonctionnalités

## 📝 Licence

Ce projet est sous licence **MIT** - voir fichier [LICENSE](LICENSE)

## 👥 Support

Pour toute question ou problème :
- 📧 **Issues GitHub** : Signaler des bugs
- 💬 **Discussions** : Poser des questions
- 📧 **Pull Requests** : Proposer des améliorations

## 🎯 Roadmap

### Version 1.0 (Actuelle)
- ✅ Frontend Flutter complet
- ✅ Backend FastAPI fonctionnel
- ✅ Connexion frontend-backend
- ✅ Documentation API

### Version 1.1 (En cours)
- 🔄 Base de données PostgreSQL
- 🔄 Upload d'images
- 🔄 Tests automatisés
- 🔄 CI/CD GitHub Actions

### Version 2.0 (Futur)
- 📱 Application mobile native (iOS/Android)
- 🌐 Hébergement cloud
- 📊 Analytics et monitoring
- 🔄 Notifications push

---

**🌍 Akwaba Trust - Promotion du tourisme patrimonial africain**

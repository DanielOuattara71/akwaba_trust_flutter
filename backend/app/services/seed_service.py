from sqlalchemy.orm import Session

from ..models import Artisan, Category, Destination, Oeuvre, User, UserRole
from .auth_service import AuthService


class SeedService:
    @staticmethod
    def _upsert_destination(db: Session, payload: dict) -> None:
        existing = db.query(Destination).filter(Destination.title == payload["title"]).first()
        if existing:
            for key, value in payload.items():
                setattr(existing, key, value)
            return
        db.add(Destination(**payload))

    @staticmethod
    def seed_initial_data(db: Session) -> None:
        """Seed minimal data so the frontend has real API-backed content."""
        if db.query(User).count() == 0:
            tourist = User(
                email="alex@akwaba.app",
                username="alex",
                full_name="Alex Kouame",
                password_hash=AuthService.get_password_hash("Password123!"),
                role=UserRole.TOURIST,
                tokens_balance=1250.0,
            )
            artisan_user = User(
                email="artisan@akwaba.app",
                username="kente_master",
                full_name="Mamadou Konate",
                password_hash=AuthService.get_password_hash("Password123!"),
                role=UserRole.ARTISAN,
                tokens_balance=320.0,
            )
            admin = User(
                email="admin@akwaba.app",
                username="admin",
                full_name="Admin Akwaba",
                password_hash=AuthService.get_password_hash("Password123!"),
                role=UserRole.ADMIN,
                tokens_balance=0.0,
            )
            db.add_all([tourist, artisan_user, admin])
            db.flush()

            artisan_profile = Artisan(
                user_id=artisan_user.id,
                specialty="Textile",
                description="Tisserand traditionnel de Kente",
                workshop_address="Grand-Bassam, Côte d'Ivoire",
                workshop_lat=5.2000,
                workshop_lng=-3.7333,
                years_experience=12,
                certification_number="AKW-ART-001",
                is_verified=True,
                rating=4.8,
            )
            db.add(artisan_profile)

        admin = db.query(User).filter(User.role == UserRole.ADMIN).first()
        if not admin:
            admin = User(
                email="admin@akwaba.app",
                username="admin",
                full_name="Admin Akwaba",
                password_hash=AuthService.get_password_hash("Password123!"),
                role=UserRole.ADMIN,
                tokens_balance=0.0,
            )
            db.add(admin)
            db.flush()
        admin_id = admin.id if admin else None
        artisan_user = db.query(User).filter(User.role == UserRole.ARTISAN).first()

        if not artisan_user:
            artisan_user = User(
                email="artisan@akwaba.app",
                username="kente_master",
                full_name="Mamadou Konate",
                password_hash=AuthService.get_password_hash("Password123!"),
                role=UserRole.ARTISAN,
                tokens_balance=320.0,
            )
            db.add(artisan_user)
            db.flush()

        destinations = [
            {
                "title": "Basilique Notre-Dame de la Paix",
                "description": "Site historique emblématique de Yamoussoukro et l'un des monuments religieux les plus marquants d'Afrique.",
                "category": Category.HISTORICAL,
                "location_lat": 6.8093,
                "location_lng": -5.2733,
                "address": "Yamoussoukro, Côte d'Ivoire",
                "region": "District autonome de Yamoussoukro",
                "country": "Côte d'Ivoire",
                "image_url": "https://images.unsplash.com/photo-1575908539614-ff89490f4a78?auto=format&fit=crop&w=1400&q=80",
                "rating": 4.9,
                "visit_duration": "2 hours",
                "entry_fee": 5.0,
                "is_featured": True,
                "owner_id": admin_id,
                "is_active": True,
            },
            {
                "title": "Parc National de Taï",
                "description": "Le plus grand parc national d'Afrique de l'Ouest, réputé pour sa biodiversité exceptionnelle.",
                "category": Category.NATURAL,
                "location_lat": 6.2537,
                "location_lng": -4.7650,
                "address": "Parc National de Taï, Côte d'Ivoire",
                "region": "Bas-Sassandra",
                "country": "Côte d'Ivoire",
                "image_url": "https://images.unsplash.com/photo-1472396961693-142e6e269027?auto=format&fit=crop&w=1400&q=80",
                "rating": 4.8,
                "visit_duration": "Half day",
                "entry_fee": 8.0,
                "is_featured": True,
                "owner_id": admin_id,
                "is_active": True,
            },
            {
                "title": "Parcours Gastronomique d'Abidjan",
                "description": "Découverte de plats ivoiriens authentiques: attiéké-poisson, alloco, garba et sauces traditionnelles.",
                "category": Category.CULTURAL,
                "location_lat": 5.3364,
                "location_lng": -4.0267,
                "address": "Abidjan, Côte d'Ivoire",
                "region": "Abidjan",
                "country": "Côte d'Ivoire",
                "image_url": "https://images.unsplash.com/photo-1543353071-10c8ba85a904?auto=format&fit=crop&w=1400&q=80",
                "rating": 4.7,
                "visit_duration": "3 hours",
                "entry_fee": 0.0,
                "is_featured": True,
                "owner_id": admin_id,
                "is_active": True,
            },
            {
                "title": "Village Artisanal de Katiola",
                "description": "Village d'artisans reconnu pour la sculpture, le tissage et les objets d'art traditionnels.",
                "category": Category.ARTISANAL,
                "location_lat": 8.1382,
                "location_lng": -5.1005,
                "address": "Katiola, Côte d'Ivoire",
                "region": "Hambol",
                "country": "Côte d'Ivoire",
                "image_url": "https://images.unsplash.com/photo-1459908676235-d5f02a50184b?auto=format&fit=crop&w=1400&q=80",
                "rating": 4.6,
                "visit_duration": "Half day",
                "entry_fee": 2.0,
                "is_featured": True,
                "owner_id": admin_id,
                "is_active": True,
            },
        ]
        for payload in destinations:
            SeedService._upsert_destination(db, payload)

        keep_titles = {item["title"] for item in destinations}
        legacy_titles = {"Basilique Saint-Paul", "Marché de Grand-Bassam"}
        for legacy in legacy_titles:
            if legacy not in keep_titles:
                item = db.query(Destination).filter(Destination.title == legacy).first()
                if item:
                    item.is_active = False

        artisan_id = artisan_user.id if artisan_user else None
        if not artisan_id:
            db.commit()
            return

        oeuvres = [
            Oeuvre(
                title="Talking Drum (Tama)",
                description="Instrument traditionnel utilisé par les griots.",
                category=Category.CULTURAL,
                materials="Bois, cuir",
                dimensions="45x20 cm",
                weight=2.5,
                price=120.0,
                image_url="https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800",
                qr_code_url="",
                blockchain_hash="a" * 64,
                is_authentic=True,
                is_for_sale=True,
                artisan_id=artisan_id,
            ),
            Oeuvre(
                title="Pagne Kente Royal",
                description="Textile tissé selon une technique ancestrale.",
                category=Category.ARTISANAL,
                materials="Coton, soie",
                dimensions="2x1 m",
                weight=0.6,
                price=200.0,
                image_url="https://images.unsplash.com/photo-1547036967-23d11aacaee0?w=800",
                qr_code_url="",
                blockchain_hash="b" * 64,
                is_authentic=True,
                is_for_sale=True,
                artisan_id=artisan_id,
            ),
        ]
        for oeuvre in oeuvres:
            existing = db.query(Oeuvre).filter(Oeuvre.title == oeuvre.title).first()
            if not existing:
                db.add(oeuvre)
        db.commit()

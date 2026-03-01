from typing import List, Optional
from sqlalchemy.orm import Session
from sqlalchemy import and_, or_, desc, func
from ..models import Destination, Review, User, Category, DestinationFavorite, UserEvent
from ..schemas import DestinationCreate, DestinationUpdate, ReviewCreate
from .auth_service import AuthService

class DestinationService:
    
    @staticmethod
    def create_destination(db: Session, destination: DestinationCreate, owner_id: int) -> Destination:
        """Crée une nouvelle destination"""
        db_destination = Destination(**destination.dict(), owner_id=owner_id)
        db.add(db_destination)
        db.commit()
        db.refresh(db_destination)
        return db_destination
    
    @staticmethod
    def get_destination(db: Session, destination_id: int) -> Optional[Destination]:
        """Récupère une destination par son ID"""
        return db.query(Destination).filter(Destination.id == destination_id).first()
    
    @staticmethod
    def get_destinations(
        db: Session, 
        skip: int = 0, 
        limit: int = 100,
        category: Optional[Category] = None,
        region: Optional[str] = None,
        featured: Optional[bool] = None,
        search: Optional[str] = None
    ) -> tuple[List[Destination], int]:
        """Récupère la liste des destinations avec filtres"""
        query = db.query(Destination).filter(Destination.is_active == True)
        
        if category:
            query = query.filter(Destination.category == category)
        
        if region:
            query = query.filter(Destination.region.ilike(f"%{region}%"))
        
        if featured is not None:
            query = query.filter(Destination.is_featured == featured)
        
        if search:
            query = query.filter(
                or_(
                    Destination.title.ilike(f"%{search}%"),
                    Destination.description.ilike(f"%{search}%"),
                    Destination.address.ilike(f"%{search}%")
                )
            )
        
        # Compter le total
        total = query.count()
        
        # Appliquer pagination
        destinations = query.order_by(desc(Destination.created_at)).offset(skip).limit(limit).all()
        
        return destinations, total
    
    @staticmethod
    def update_destination(db: Session, destination_id: int, destination: DestinationUpdate) -> Optional[Destination]:
        """Met à jour une destination"""
        db_destination = db.query(Destination).filter(Destination.id == destination_id).first()
        if not db_destination:
            return None
        
        update_data = destination.dict(exclude_unset=True)
        for field, value in update_data.items():
            setattr(db_destination, field, value)
        
        db.commit()
        db.refresh(db_destination)
        return db_destination
    
    @staticmethod
    def delete_destination(db: Session, destination_id: int) -> bool:
        """Supprime une destination (désactive)"""
        db_destination = db.query(Destination).filter(Destination.id == destination_id).first()
        if not db_destination:
            return False
        
        db_destination.is_active = False
        db.commit()
        return True
    
    @staticmethod
    def get_featured_destinations(db: Session, limit: int = 10) -> List[Destination]:
        """Récupère les destinations mises en avant"""
        return db.query(Destination).filter(
            and_(Destination.is_active == True, Destination.is_featured == True)
        ).order_by(desc(Destination.rating)).limit(limit).all()
    
    @staticmethod
    def get_destinations_by_region(db: Session, region: str, limit: int = 20) -> List[Destination]:
        """Récupère les destinations par région"""
        return db.query(Destination).filter(
            and_(
                Destination.is_active == True,
                Destination.region.ilike(f"%{region}%")
            )
        ).order_by(desc(Destination.rating)).limit(limit).all()
    
    @staticmethod
    def search_destinations_nearby(
        db: Session, 
        lat: float, 
        lng: float, 
        radius_km: float = 50,
        limit: int = 20
    ) -> List[Destination]:
        """Recherche des destinations à proximité (approximation simple)"""
        # Pour une vraie implémentation, utiliser PostGIS ou une librairie de géolocalisation
        # Ici, on fait une approximation simple avec des coordonnées
        lat_delta = radius_km / 111.0  # 1 degré latitude ≈ 111 km
        lng_delta = radius_km / (111.0 * abs(lat))  # 1 degré longitude ≈ 111 km * cos(latitude)
        
        return db.query(Destination).filter(
            and_(
                Destination.is_active == True,
                Destination.location_lat.between(lat - lat_delta, lat + lat_delta),
                Destination.location_lng.between(lng - lng_delta, lng + lng_delta)
            )
        ).order_by(desc(Destination.rating)).limit(limit).all()
    
    @staticmethod
    def add_review(db: Session, review: ReviewCreate, user_id: int) -> Review:
        """Ajoute un avis sur une destination"""
        db_review = Review(**review.dict(), user_id=user_id)
        db.add(db_review)
        db.commit()
        db.refresh(db_review)
        
        # Mettre à jour la note moyenne de la destination
        DestinationService._update_destination_rating(db, review.destination_id)
        
        return db_review
    
    @staticmethod
    def _update_destination_rating(db: Session, destination_id: int):
        """Met à jour la note moyenne d'une destination"""
        avg_rating = db.query(func.avg(Review.rating)).filter(
            Review.destination_id == destination_id
        ).scalar()
        
        if avg_rating:
            db.query(Destination).filter(Destination.id == destination_id).update({
                "rating": float(avg_rating)
            })
            db.commit()
    
    @staticmethod
    def get_reviews(db: Session, destination_id: int, skip: int = 0, limit: int = 50) -> List[Review]:
        """Récupère les avis d'une destination"""
        return db.query(Review).filter(
            Review.destination_id == destination_id
        ).order_by(desc(Review.created_at)).offset(skip).limit(limit).all()

    @staticmethod
    def add_favorite(db: Session, user_id: int, destination_id: int) -> DestinationFavorite:
        favorite = db.query(DestinationFavorite).filter(
            DestinationFavorite.user_id == user_id,
            DestinationFavorite.destination_id == destination_id,
        ).first()
        if favorite:
            return favorite

        favorite = DestinationFavorite(user_id=user_id, destination_id=destination_id)
        db.add(favorite)
        db.add(
            UserEvent(
                user_id=user_id,
                entity_type="destination",
                entity_id=destination_id,
                event_type="favorite_add",
                score=1.5,
            )
        )
        db.commit()
        db.refresh(favorite)
        return favorite

    @staticmethod
    def remove_favorite(db: Session, user_id: int, destination_id: int) -> bool:
        favorite = db.query(DestinationFavorite).filter(
            DestinationFavorite.user_id == user_id,
            DestinationFavorite.destination_id == destination_id,
        ).first()
        if not favorite:
            return False
        db.delete(favorite)
        db.add(
            UserEvent(
                user_id=user_id,
                entity_type="destination",
                entity_id=destination_id,
                event_type="favorite_remove",
                score=0.2,
            )
        )
        db.commit()
        return True

    @staticmethod
    def get_user_favorites(db: Session, user_id: int, skip: int = 0, limit: int = 100) -> List[Destination]:
        rows = (
            db.query(Destination)
            .join(DestinationFavorite, DestinationFavorite.destination_id == Destination.id)
            .filter(
                DestinationFavorite.user_id == user_id,
                Destination.is_active == True,
            )
            .order_by(desc(DestinationFavorite.created_at))
            .offset(skip)
            .limit(limit)
            .all()
        )
        return rows

    @staticmethod
    def is_favorite(db: Session, user_id: int, destination_id: int) -> bool:
        return db.query(DestinationFavorite).filter(
            DestinationFavorite.user_id == user_id,
            DestinationFavorite.destination_id == destination_id,
        ).first() is not None

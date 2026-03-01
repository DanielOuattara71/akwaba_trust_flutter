from fastapi import APIRouter, Depends, HTTPException, status, UploadFile, File
from sqlalchemy.orm import Session
from typing import List, Optional
from ..database import get_db
from ..services.destination_service import DestinationService
from ..services.token_service import TokenService
from ..schemas import (
    DestinationCreate, 
    DestinationUpdate, 
    DestinationResponse, 
    ReviewCreate,
    ReviewResponse,
    PaginatedResponse,
    Category
)
from .auth import get_current_user
from ..models import User, UserRole

router = APIRouter(prefix="/destinations", tags=["destinations"])

@router.post("/", response_model=DestinationResponse)
async def create_destination(
    destination: DestinationCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Créer une nouvelle destination"""
    new_destination = DestinationService.create_destination(db, destination, current_user.id)
    return new_destination

@router.get("/", response_model=PaginatedResponse)
async def get_destinations(
    skip: int = 0,
    limit: int = 20,
    category: Optional[Category] = None,
    region: Optional[str] = None,
    featured: Optional[bool] = None,
    search: Optional[str] = None,
    db: Session = Depends(get_db)
):
    """Récupérer la liste des destinations avec filtres"""
    destinations, total = DestinationService.get_destinations(
        db, skip=skip, limit=limit, category=category, region=region, featured=featured, search=search
    )
    
    return PaginatedResponse(
        items=[dest.__dict__ for dest in destinations],
        total=total,
        page=skip // limit + 1,
        size=limit,
        pages=(total + limit - 1) // limit
    )

@router.get("/featured", response_model=List[DestinationResponse])
async def get_featured_destinations(
    limit: int = 10,
    db: Session = Depends(get_db)
):
    """Récupérer les destinations mises en avant"""
    destinations = DestinationService.get_featured_destinations(db, limit)
    return destinations

@router.get("/favorites/me", response_model=List[DestinationResponse])
async def get_my_favorites(
    skip: int = 0,
    limit: int = 100,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Récupérer les destinations favorites de l'utilisateur connecté"""
    return DestinationService.get_user_favorites(db, current_user.id, skip=skip, limit=limit)

@router.get("/region/{region}", response_model=List[DestinationResponse])
async def get_destinations_by_region(
    region: str,
    limit: int = 20,
    db: Session = Depends(get_db)
):
    """Récupérer les destinations par région"""
    destinations = DestinationService.get_destinations_by_region(db, region, limit)
    return destinations

@router.get("/nearby", response_model=List[DestinationResponse])
async def get_nearby_destinations(
    lat: float,
    lng: float,
    radius_km: float = 50,
    limit: int = 20,
    db: Session = Depends(get_db)
):
    """Rechercher des destinations à proximité"""
    destinations = DestinationService.search_destinations_nearby(db, lat, lng, radius_km, limit)
    return destinations

@router.get("/{destination_id}", response_model=DestinationResponse)
async def get_destination(destination_id: int, db: Session = Depends(get_db)):
    """Récupérer une destination spécifique"""
    destination = DestinationService.get_destination(db, destination_id)
    if not destination:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Destination not found"
        )
    return destination

@router.post("/{destination_id}/favorite")
async def add_destination_favorite(
    destination_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    destination = DestinationService.get_destination(db, destination_id)
    if not destination or not destination.is_active:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Destination not found",
        )
    DestinationService.add_favorite(db, current_user.id, destination_id)
    return {"is_favorite": True, "destination_id": destination_id}

@router.delete("/{destination_id}/favorite")
async def remove_destination_favorite(
    destination_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    removed = DestinationService.remove_favorite(db, current_user.id, destination_id)
    return {"is_favorite": False, "destination_id": destination_id, "removed": removed}

@router.put("/{destination_id}", response_model=DestinationResponse)
async def update_destination(
    destination_id: int,
    destination: DestinationUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Mettre à jour une destination"""
    updated_destination = DestinationService.update_destination(db, destination_id, destination)
    if not updated_destination:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Destination not found"
        )
    
    # Vérifier que l'utilisateur est le propriétaire ou un admin
    if updated_destination.owner_id != current_user.id and current_user.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized to update this destination"
        )
    
    return updated_destination

@router.delete("/{destination_id}")
async def delete_destination(
    destination_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Supprimer une destination"""
    # Vérifier que la destination existe
    destination = DestinationService.get_destination(db, destination_id)
    if not destination:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Destination not found"
        )
    
    # Vérifier que l'utilisateur est le propriétaire ou un admin
    if destination.owner_id != current_user.id and current_user.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized to delete this destination"
        )
    
    success = DestinationService.delete_destination(db, destination_id)
    if not success:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Failed to delete destination"
        )
    
    return {"message": "Destination deleted successfully"}

@router.post("/{destination_id}/reviews", response_model=ReviewResponse)
async def add_review(
    destination_id: int,
    review: ReviewCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Ajouter un avis sur une destination"""
    # Vérifier que la destination existe
    destination = DestinationService.get_destination(db, destination_id)
    if not destination:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Destination not found"
        )
    
    # Créer l'avis
    review.destination_id = destination_id
    new_review = DestinationService.add_review(db, review, current_user.id)
    
    # Récompenser des tokens pour l'avis
    TokenService.award_review_tokens(db, current_user.id, destination_id)
    
    return new_review

@router.get("/{destination_id}/reviews", response_model=List[ReviewResponse])
async def get_reviews(
    destination_id: int,
    skip: int = 0,
    limit: int = 50,
    db: Session = Depends(get_db)
):
    """Récupérer les avis d'une destination"""
    # Vérifier que la destination existe
    destination = DestinationService.get_destination(db, destination_id)
    if not destination:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Destination not found"
        )
    
    reviews = DestinationService.get_reviews(db, destination_id, skip, limit)
    return reviews

@router.post("/{destination_id}/visit")
async def mark_visit(
    destination_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Marquer une visite et récompenser des tokens"""
    # Vérifier que la destination existe
    destination = DestinationService.get_destination(db, destination_id)
    if not destination:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Destination not found"
        )
    
    # Récompenser des tokens pour la visite
    transaction = TokenService.award_visit_tokens(db, current_user.id, destination_id)
    
    return {
        "message": "Visit marked successfully",
        "tokens_earned": transaction.amount,
        "new_balance": current_user.tokens_balance
    }

@router.post("/{destination_id}/upload-image")
async def upload_destination_image(
    destination_id: int,
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Uploader une image pour une destination"""
    # Vérifier que la destination existe et que l'utilisateur est autorisé
    destination = DestinationService.get_destination(db, destination_id)
    if not destination:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Destination not found"
        )
    
    if destination.owner_id != current_user.id and current_user.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized to upload image for this destination"
        )
    
    # TODO: Implémenter l'upload de fichier
    # Pour l'instant, retourner une URL simulée
    image_url = f"/uploads/destinations/{destination_id}/{file.filename}"
    
    # Mettre à jour la destination avec l'URL de l'image
    from ..schemas import DestinationUpdate
    update_data = DestinationUpdate(image_url=image_url)
    DestinationService.update_destination(db, destination_id, update_data)
    
    return {"message": "Image uploaded successfully", "image_url": image_url}

from fastapi import APIRouter, Depends, HTTPException, status, UploadFile, File
from sqlalchemy.orm import Session
from typing import List, Optional
from ..database import get_db
from ..services.verification_service import OeuvreService, VerificationService
from ..services.token_service import TokenService
from ..schemas import (
    OeuvreCreate, 
    OeuvreUpdate, 
    OeuvreResponse, 
    VerificationCreate,
    VerificationResponse,
    PaginatedResponse
)
from .auth import get_current_user
from ..models import User, UserRole

router = APIRouter(prefix="/oeuvres", tags=["oeuvres"])

@router.post("/", response_model=OeuvreResponse)
async def create_oeuvre(
    oeuvre: OeuvreCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Créer une nouvelle œuvre (artisan uniquement)"""
    if current_user.role != UserRole.ARTISAN:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only artisans can create oeuvres"
        )
    
    new_oeuvre = OeuvreService.create_oeuvre(db, oeuvre, current_user.id)
    return new_oeuvre

@router.get("/", response_model=PaginatedResponse)
async def get_oeuvres(
    skip: int = 0,
    limit: int = 20,
    for_sale: Optional[bool] = None,
    db: Session = Depends(get_db)
):
    """Récupérer la liste des œuvres"""
    oeuvres, total = OeuvreService.get_all_oeuvres(db, skip, limit, for_sale)
    
    return PaginatedResponse(
        items=[oeuvre.__dict__ for oeuvre in oeuvres],
        total=total,
        page=skip // limit + 1,
        size=limit,
        pages=(total + limit - 1) // limit
    )

@router.get("/artisan/{artisan_id}", response_model=PaginatedResponse)
async def get_oeuvres_by_artisan(
    artisan_id: int,
    skip: int = 0,
    limit: int = 20,
    db: Session = Depends(get_db)
):
    """Récupérer les œuvres d'un artisan"""
    oeuvres, total = OeuvreService.get_oeuvres_by_artisan(db, artisan_id, skip, limit)
    
    return PaginatedResponse(
        items=[oeuvre.__dict__ for oeuvre in oeuvres],
        total=total,
        page=skip // limit + 1,
        size=limit,
        pages=(total + limit - 1) // limit
    )

@router.get("/{oeuvre_id}", response_model=OeuvreResponse)
async def get_oeuvre(oeuvre_id: int, db: Session = Depends(get_db)):
    """Récupérer une œuvre spécifique"""
    oeuvre = OeuvreService.get_oeuvre(db, oeuvre_id)
    if not oeuvre:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Oeuvre not found"
        )
    return oeuvre

@router.put("/{oeuvre_id}", response_model=OeuvreResponse)
async def update_oeuvre(
    oeuvre_id: int,
    oeuvre: OeuvreUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Mettre à jour une œuvre"""
    updated_oeuvre = OeuvreService.update_oeuvre(db, oeuvre_id, oeuvre)
    if not updated_oeuvre:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Oeuvre not found"
        )
    
    # Vérifier que l'utilisateur est l'artisan ou un admin
    if updated_oeuvre.artisan_id != current_user.id and current_user.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized to update this oeuvre"
        )
    
    return updated_oeuvre

@router.delete("/{oeuvre_id}")
async def delete_oeuvre(
    oeuvre_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Supprimer une œuvre"""
    # Vérifier que l'œuvre existe
    oeuvre = OeuvreService.get_oeuvre(db, oeuvre_id)
    if not oeuvre:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Oeuvre not found"
        )
    
    # Vérifier que l'utilisateur est l'artisan ou un admin
    if oeuvre.artisan_id != current_user.id and current_user.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized to delete this oeuvre"
        )
    
    success = OeuvreService.delete_oeuvre(db, oeuvre_id)
    if not success:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Failed to delete oeuvre"
        )
    
    return {"message": "Oeuvre deleted successfully"}

@router.post("/{oeuvre_id}/verify", response_model=VerificationResponse)
async def verify_oeuvre(
    oeuvre_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Vérifier une œuvre (scan sans image)"""
    # Vérifier que l'œuvre existe
    oeuvre = OeuvreService.get_oeuvre(db, oeuvre_id)
    if not oeuvre:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Oeuvre not found"
        )
    
    # Créer la vérification
    verification = VerificationService.verify_oeuvre_by_scan(db, oeuvre_id, current_user.id, None)
    
    # Récompenser des tokens pour la vérification
    TokenService.award_verification_tokens(db, current_user.id, oeuvre_id)
    
    return verification

@router.post("/{oeuvre_id}/scan", response_model=VerificationResponse)
async def scan_oeuvre(
    oeuvre_id: int,
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Scanner une œuvre avec image"""
    # Vérifier que l'œuvre existe
    oeuvre = OeuvreService.get_oeuvre(db, oeuvre_id)
    if not oeuvre:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Oeuvre not found"
        )
    
    # TODO: Sauvegarder l'image scannée
    scanned_image_url = f"/uploads/scans/{current_user.id}/{file.filename}"
    
    # Créer la vérification
    verification = VerificationService.verify_oeuvre_by_scan(db, oeuvre_id, current_user.id, scanned_image_url)
    
    # Récompenser des tokens pour la vérification
    TokenService.award_verification_tokens(db, current_user.id, oeuvre_id)
    
    return verification

@router.get("/hash/{blockchain_hash}", response_model=OeuvreResponse)
async def get_oeuvre_by_hash(blockchain_hash: str, db: Session = Depends(get_db)):
    """Récupérer une œuvre par son hash blockchain"""
    oeuvre = OeuvreService.get_oeuvre_by_hash(db, blockchain_hash)
    if not oeuvre:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Oeuvre not found with this hash"
        )
    return oeuvre

@router.post("/{oeuvre_id}/upload-image")
async def upload_oeuvre_image(
    oeuvre_id: int,
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Uploader une image pour une œuvre"""
    # Vérifier que l'œuvre existe et que l'utilisateur est autorisé
    oeuvre = OeuvreService.get_oeuvre(db, oeuvre_id)
    if not oeuvre:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Oeuvre not found"
        )
    
    if oeuvre.artisan_id != current_user.id and current_user.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Not authorized to upload image for this oeuvre"
        )
    
    # TODO: Implémenter l'upload de fichier
    # Pour l'instant, retourner une URL simulée
    image_url = f"/uploads/oeuvres/{oeuvre_id}/{file.filename}"
    
    # Mettre à jour l'œuvre avec l'URL de l'image
    update_data = OeuvreUpdate(image_url=image_url)
    OeuvreService.update_oeuvre(db, oeuvre_id, update_data)
    
    return {"message": "Image uploaded successfully", "image_url": image_url}

from fastapi import APIRouter, Depends, UploadFile, File, HTTPException, status
from sqlalchemy.orm import Session

from ..database import get_db
from ..models import Artisan, User
from ..services.digital_twin_service import DigitalTwinService
from ..services.token_service import TokenService
from .auth import get_current_user

router = APIRouter(tags=["discovery"])


@router.get("/live-pulse")
async def get_live_pulse(db: Session = Depends(get_db)):
    active_explorers = max(1200, db.query(User).count() * 37)
    return {
        "activeExplorers": active_explorers,
        "recentUserAvatars": [
            "https://i.pravatar.cc/40?img=1",
            "https://i.pravatar.cc/40?img=2",
            "https://i.pravatar.cc/40?img=3",
            "https://i.pravatar.cc/40?img=4",
            "https://i.pravatar.cc/40?img=5",
        ],
    }


@router.get("/artisans/map")
async def get_artisans_map(db: Session = Depends(get_db)):
    artisans = db.query(Artisan).all()
    items = []
    for artisan in artisans:
        if artisan.workshop_lat is None or artisan.workshop_lng is None:
            continue
        user = db.query(User).filter(User.id == artisan.user_id).first()
        items.append(
            {
                "id": str(artisan.id),
                "name": user.full_name if user else "Artisan",
                "lat": artisan.workshop_lat,
                "lng": artisan.workshop_lng,
                "category": artisan.specialty,
                "rating": artisan.rating or 4.5,
                "image": "https://picsum.photos/seed/artisan{}/100/100.jpg".format(artisan.id),
                "address": artisan.workshop_address,
            }
        )
    return {"items": items}


@router.get("/verification/preview")
async def get_verification_preview():
    return {
        "productTitle": "Authentic Artisan Product",
        "verifiedBy": "Verified via Akwaba Trust Ledger",
        "confidenceScore": 0.93,
        "nftCertificateId": "#ATE-9921-X",
        "provenanceLabel": "PROVENANCE",
        "provenanceValue": "KENTE MASTER",
        "isVerified": True,
    }


@router.post("/verification/scan")
async def scan_and_verify_artwork(
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    if not file.filename:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Missing file name",
        )

    content = await file.read()
    if not content:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Empty image file",
        )

    try:
        result = DigitalTwinService.verify_scan_against_catalog(
            db=db,
            user_id=current_user.id,
            image_bytes=content,
            original_filename=file.filename,
        )
    except ValueError as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(exc),
        ) from exc

    if result.get("isVerified") and result.get("matchedOeuvreId"):
        TokenService.award_verification_tokens(db, current_user.id, int(result["matchedOeuvreId"]))

    return result


@router.get("/oral-story/featured")
async def get_featured_oral_story():
    return {
        "id": "story_1",
        "title": "La Prophétie des Tisserands",
        "storytellerName": "Mamadou Konate",
        "storytellerSubtitle": "Griot traditionnel",
        "storytellerImageUrl": "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=600",
        "locationImageUrl": "https://images.unsplash.com/photo-1590490359854-dfba19688d70?w=600",
        "totalDurationSeconds": 900,
        "currentPositionSeconds": 0,
        "tokenCost": 5.0,
        "availableLanguages": ["Français", "Anglais", "Bambara"],
        "selectedLanguage": "Français",
    }

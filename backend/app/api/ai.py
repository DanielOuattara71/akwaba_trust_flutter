from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session

from ..database import get_db
from ..schemas import UserEventCreate, UserInterestsUpdate
from ..services.ai_service import AIService
from .auth import get_current_user
from ..models import User

router = APIRouter(prefix="/ai", tags=["ai"])


@router.post("/interests")
async def save_interests(
    payload: UserInterestsUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    records = AIService.set_user_interests(db, current_user.id, payload.interests)
    return {"saved": len(records), "interests": [r.interest_tag for r in records]}


@router.post("/events")
async def track_event(
    payload: UserEventCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    event = AIService.track_event(
        db=db,
        user_id=current_user.id,
        entity_type=payload.entity_type,
        entity_id=payload.entity_id,
        event_type=payload.event_type,
        score=payload.score,
        metadata=payload.metadata,
    )
    return {"id": event.id, "status": "tracked"}


@router.get("/recommendations")
async def recommendations(
    limit: int = 10,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    items = AIService.get_recommendations(db, user_id=current_user.id, limit=limit)
    return {
        "items": items,
        "total": len(items),
        "page": 1,
        "size": len(items),
        "pages": 1,
    }


@router.get("/trending-hidden-gems")
async def trending_hidden_gems(limit: int = 10, db: Session = Depends(get_db)):
    items = AIService.get_trending_hidden_gems(db, limit=limit)
    return {"items": items, "total": len(items)}


@router.get("/story/{destination_id}")
async def story(destination_id: int, lang: str = "fr", db: Session = Depends(get_db)):
    payload = AIService.build_story(db, destination_id, lang=lang)
    if not payload:
        raise HTTPException(status_code=404, detail="Destination not found")
    return payload


@router.get("/voice-note/{destination_id}")
async def voice_note(destination_id: int, lang: str = "fr", db: Session = Depends(get_db)):
    payload = AIService.get_voice_note(db, destination_id, lang=lang)
    if not payload:
        raise HTTPException(status_code=404, detail="Destination not found")
    return payload

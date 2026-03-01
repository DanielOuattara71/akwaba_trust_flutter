import json
import os
from datetime import datetime, timedelta, timezone
from typing import Optional

from fastapi import APIRouter, Depends, File, Form, HTTPException, UploadFile, status
from sqlalchemy import func
from sqlalchemy.orm import Session

from ..database import get_db
from ..models import Oeuvre, OeuvreReferenceImage, User, UserEvent, Verification, VerificationStatus
from ..schemas import Category, OeuvreCreate, OeuvreUpdate
from ..services.digital_twin_service import DigitalTwinService
from ..services.verification_service import OeuvreService
from .auth import get_current_user

router = APIRouter(prefix="/admin", tags=["admin"])


def _require_admin(current_user: User) -> None:
    if current_user.role.value != "admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Admin access required",
        )


@router.get("/overview")
async def admin_overview(
    days: int = 30,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    _require_admin(current_user)
    cutoff = datetime.now(timezone.utc) - timedelta(days=days)

    total_oeuvres = db.query(Oeuvre).count()
    certified_oeuvres = db.query(Oeuvre).filter(Oeuvre.is_authentic == True).count()
    total_references = db.query(OeuvreReferenceImage).count()
    total_scans = db.query(Verification).count()
    scans_period = db.query(Verification).filter(Verification.created_at >= cutoff).count()
    verified_scans = db.query(Verification).filter(Verification.blockchain_verified == True).count()
    rejected_scans = db.query(Verification).filter(Verification.status == VerificationStatus.REJECTED).count()

    top_oeuvres = (
        db.query(
            Oeuvre.id,
            Oeuvre.title,
            func.count(Verification.id).label("scan_count"),
        )
        .join(Verification, Verification.oeuvre_id == Oeuvre.id)
        .group_by(Oeuvre.id, Oeuvre.title)
        .order_by(func.count(Verification.id).desc())
        .limit(10)
        .all()
    )

    recent_events = (
        db.query(UserEvent)
        .filter(UserEvent.created_at >= cutoff)
        .order_by(UserEvent.created_at.desc())
        .limit(50)
        .all()
    )

    return {
        "period_days": days,
        "totals": {
            "oeuvres": total_oeuvres,
            "certified_oeuvres": certified_oeuvres,
            "reference_images": total_references,
            "total_scans": total_scans,
            "scans_in_period": scans_period,
            "verified_scans": verified_scans,
            "rejected_scans": rejected_scans,
        },
        "top_oeuvres": [
            {"id": item.id, "title": item.title, "scan_count": int(item.scan_count)} for item in top_oeuvres
        ],
        "recent_events": [
            {
                "id": event.id,
                "entity_type": event.entity_type,
                "entity_id": event.entity_id,
                "event_type": event.event_type,
                "score": event.score,
                "created_at": event.created_at,
            }
            for event in recent_events
        ],
    }


@router.get("/oeuvres")
async def admin_list_oeuvres(
    skip: int = 0,
    limit: int = 50,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    _require_admin(current_user)
    query = db.query(Oeuvre).order_by(Oeuvre.created_at.desc())
    total = query.count()
    items = query.offset(skip).limit(limit).all()
    return {
        "items": [
            {
                "id": item.id,
                "title": item.title,
                "description": item.description,
                "category": item.category.value if hasattr(item.category, "value") else str(item.category),
                "materials": item.materials,
                "dimensions": item.dimensions,
                "price": item.price,
                "is_authentic": item.is_authentic,
                "is_for_sale": item.is_for_sale,
                "image_url": item.image_url,
                "blockchain_hash": item.blockchain_hash,
                "artisan_id": item.artisan_id,
                "created_at": item.created_at,
                "reference_count": len(item.reference_images),
            }
            for item in items
        ],
        "total": total,
        "page": skip // limit + 1,
        "size": limit,
        "pages": (total + limit - 1) // limit if limit else 1,
    }


@router.post("/oeuvres")
async def admin_create_oeuvre(
    title: str = Form(...),
    description: str = Form(...),
    category: Category = Form(...),
    materials: Optional[str] = Form(None),
    dimensions: Optional[str] = Form(None),
    weight: Optional[float] = Form(None),
    price: Optional[float] = Form(None),
    image: Optional[UploadFile] = File(None),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    _require_admin(current_user)

    payload = OeuvreCreate(
        title=title,
        description=description,
        category=category,
        materials=materials,
        dimensions=dimensions,
        weight=weight,
        price=price,
    )
    oeuvre = OeuvreService.create_oeuvre(db, payload, current_user.id)

    if image and image.filename:
        content = await image.read()
        if content:
            rel_dir = os.path.join("uploads", "oeuvres", str(oeuvre.id))
            os.makedirs(rel_dir, exist_ok=True)
            filename = DigitalTwinService._safe_filename(image.filename)
            path = os.path.join(rel_dir, filename)
            with open(path, "wb") as f:
                f.write(content)
            oeuvre.image_url = "/" + path.replace("\\", "/")
            db.commit()
            db.refresh(oeuvre)

    return {
        "id": oeuvre.id,
        "title": oeuvre.title,
        "blockchain_hash": oeuvre.blockchain_hash,
        "image_url": oeuvre.image_url,
    }


@router.put("/oeuvres/{oeuvre_id}")
async def admin_update_oeuvre(
    oeuvre_id: int,
    payload: OeuvreUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    _require_admin(current_user)
    raise HTTPException(
        status_code=status.HTTP_403_FORBIDDEN,
        detail="On-chain certified artworks are immutable. Update is not allowed.",
    )


@router.delete("/oeuvres/{oeuvre_id}")
async def admin_delete_oeuvre(
    oeuvre_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    _require_admin(current_user)
    raise HTTPException(
        status_code=status.HTTP_403_FORBIDDEN,
        detail="On-chain certified artworks are immutable. Delete is not allowed.",
    )


@router.get("/oeuvres/{oeuvre_id}/references")
async def admin_list_oeuvre_references(
    oeuvre_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    _require_admin(current_user)
    refs = (
        db.query(OeuvreReferenceImage)
        .filter(OeuvreReferenceImage.oeuvre_id == oeuvre_id)
        .order_by(OeuvreReferenceImage.created_at.desc())
        .all()
    )
    return {
        "items": [
            {
                "id": ref.id,
                "oeuvre_id": ref.oeuvre_id,
                "image_url": ref.image_url,
                "angle_label": ref.angle_label,
                "fingerprint": ref.fingerprint,
                "created_at": ref.created_at,
            }
            for ref in refs
        ]
    }


@router.post("/oeuvres/{oeuvre_id}/references")
async def admin_add_oeuvre_reference(
    oeuvre_id: int,
    angle_label: Optional[str] = Form(None),
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    _require_admin(current_user)
    oeuvre = OeuvreService.get_oeuvre(db, oeuvre_id)
    if not oeuvre:
        raise HTTPException(status_code=404, detail="Oeuvre not found")

    if not file.filename:
        raise HTTPException(status_code=400, detail="Missing file name")

    content = await file.read()
    if not content:
        raise HTTPException(status_code=400, detail="Empty image file")

    signature = DigitalTwinService._build_image_signature(content)
    fingerprint = signature.get("primary", "")
    if not fingerprint:
        raise HTTPException(status_code=400, detail="Unable to extract image fingerprint")

    rel_dir = os.path.join("uploads", "oeuvres_refs", str(oeuvre_id))
    os.makedirs(rel_dir, exist_ok=True)
    filename = DigitalTwinService._safe_filename(file.filename)
    timestamp = datetime.now(timezone.utc).strftime("%Y%m%d%H%M%S")
    path = os.path.join(rel_dir, f"{timestamp}_{fingerprint[:8]}_{filename}")
    with open(path, "wb") as f:
        f.write(content)

    image_url = "/" + path.replace("\\", "/")
    ref = OeuvreReferenceImage(
        oeuvre_id=oeuvre_id,
        image_url=image_url,
        angle_label=angle_label,
        fingerprint=fingerprint,
        embedding_json=json.dumps(
            {
                "fingerprint": fingerprint,
                "dhashes": signature.get("dhashes", []),
                "ahashes": signature.get("ahashes", []),
                "version": signature.get("version", 2),
            }
        ),
    )
    db.add(ref)
    db.commit()
    db.refresh(ref)

    return {
        "id": ref.id,
        "oeuvre_id": ref.oeuvre_id,
        "image_url": ref.image_url,
        "angle_label": ref.angle_label,
        "fingerprint": ref.fingerprint,
    }


@router.delete("/references/{reference_id}")
async def admin_delete_oeuvre_reference(
    reference_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    _require_admin(current_user)
    ref = db.query(OeuvreReferenceImage).filter(OeuvreReferenceImage.id == reference_id).first()
    if not ref:
        raise HTTPException(status_code=404, detail="Reference not found")
    db.delete(ref)
    db.commit()
    return {"status": "deleted", "id": reference_id}

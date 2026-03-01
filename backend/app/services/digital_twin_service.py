import hashlib
import json
import os
from datetime import datetime, timezone
from io import BytesIO
from typing import Optional

from PIL import Image, ImageOps
from sqlalchemy.orm import Session

from ..config import settings
from ..models import Oeuvre, OeuvreReferenceImage, UserEvent, Verification, VerificationStatus


class DigitalTwinService:
    """Image fingerprint + blockchain-twin registry service."""

    @staticmethod
    def _uploads_root() -> str:
        return settings.UPLOAD_DIR

    @staticmethod
    def _safe_filename(name: str) -> str:
        cleaned = "".join(c for c in (name or "scan.jpg") if c.isalnum() or c in ("-", "_", "."))
        return cleaned or "scan.jpg"

    @staticmethod
    def _hamming_distance(hex_a: str, hex_b: str) -> int:
        a = int(hex_a, 16)
        b = int(hex_b, 16)
        return (a ^ b).bit_count()

    @staticmethod
    def _to_public_upload_url(path: str) -> str:
        normalized = path.replace("\\", "/").lstrip("./")
        return f"{settings.BACKEND_PUBLIC_BASE_URL}/{normalized}"

    @staticmethod
    def _dhash_from_image_bytes(image_bytes: bytes) -> str:
        try:
            image = Image.open(BytesIO(image_bytes)).convert("L").resize((9, 8))
        except Exception as exc:
            raise ValueError("Unsupported or corrupted image file") from exc
        pixels = list(image.getdata())
        bits = []
        for row in range(8):
            row_start = row * 9
            for col in range(8):
                left = pixels[row_start + col]
                right = pixels[row_start + col + 1]
                bits.append(1 if left > right else 0)

        value = 0
        for bit in bits:
            value = (value << 1) | bit
        return f"{value:016x}"

    @staticmethod
    def _average_hash_from_image(image: Image.Image) -> str:
        small = image.convert("L").resize((8, 8))
        pixels = list(small.getdata())
        avg = sum(pixels) / len(pixels)
        bits = [1 if p >= avg else 0 for p in pixels]
        value = 0
        for bit in bits:
            value = (value << 1) | bit
        return f"{value:016x}"

    @staticmethod
    def _difference_hash_from_image(image: Image.Image) -> str:
        gray = image.convert("L").resize((9, 8))
        pixels = list(gray.getdata())
        bits = []
        for row in range(8):
            row_start = row * 9
            for col in range(8):
                left = pixels[row_start + col]
                right = pixels[row_start + col + 1]
                bits.append(1 if left > right else 0)
        value = 0
        for bit in bits:
            value = (value << 1) | bit
        return f"{value:016x}"

    @staticmethod
    def _open_normalized_image(image_bytes: bytes) -> Image.Image:
        try:
            img = Image.open(BytesIO(image_bytes))
            img = ImageOps.exif_transpose(img)
            return img.convert("RGB")
        except Exception as exc:
            raise ValueError("Unsupported or corrupted image file") from exc

    @staticmethod
    def _build_image_signature(image_bytes: bytes) -> dict:
        """
        Build a robust signature with rotation variants.
        This keeps matching resilient to phone orientation and framing variance.
        """
        base = DigitalTwinService._open_normalized_image(image_bytes)
        variants = [
            base,
            base.rotate(90, expand=True),
            base.rotate(180, expand=True),
            base.rotate(270, expand=True),
        ]
        dhashes = []
        ahashes = []
        for image in variants:
            dhashes.append(DigitalTwinService._difference_hash_from_image(image))
            ahashes.append(DigitalTwinService._average_hash_from_image(image))
        # Deduplicate while preserving order.
        dhashes = list(dict.fromkeys(dhashes))
        ahashes = list(dict.fromkeys(ahashes))
        return {
            "dhashes": dhashes,
            "ahashes": ahashes,
            "primary": dhashes[0] if dhashes else "",
            "version": 2,
        }

    @staticmethod
    def _extract_ref_hash_sets(ref: OeuvreReferenceImage) -> tuple[list[str], list[str]]:
        dhashes: list[str] = []
        ahashes: list[str] = []
        if ref.embedding_json:
            try:
                payload = json.loads(ref.embedding_json)
                for item in payload.get("dhashes", []):
                    if isinstance(item, str) and item:
                        dhashes.append(item)
                for item in payload.get("ahashes", []):
                    if isinstance(item, str) and item:
                        ahashes.append(item)
                if not dhashes and isinstance(payload.get("fingerprint"), str):
                    dhashes.append(payload["fingerprint"])
            except Exception:
                pass
        if ref.fingerprint:
            dhashes.append(ref.fingerprint)
        return list(dict.fromkeys(dhashes)), list(dict.fromkeys(ahashes))

    @staticmethod
    def _signature_from_local_upload_url(image_url: Optional[str]) -> Optional[dict]:
        if not image_url or not image_url.startswith("/uploads/"):
            return None
        local_path = image_url.lstrip("/")
        if not os.path.exists(local_path):
            return None
        try:
            with open(local_path, "rb") as f:
                return DigitalTwinService._build_image_signature(f.read())
        except Exception:
            return None

    @staticmethod
    def _best_similarity(signature_a: dict, dhashes_b: list[str], ahashes_b: list[str]) -> tuple[float, int]:
        best = 0.0
        best_distance = 64
        for scan_hash in signature_a.get("dhashes", []):
            for ref_hash in dhashes_b:
                distance = DigitalTwinService._hamming_distance(scan_hash, ref_hash)
                similarity = max(0.0, 1.0 - (distance / 64.0))
                if similarity > best:
                    best = similarity
                    best_distance = distance
        # Blend with average hash if available to reduce angle/light sensitivity.
        if signature_a.get("ahashes") and ahashes_b:
            ah_best = 0.0
            for scan_hash in signature_a.get("ahashes", []):
                for ref_hash in ahashes_b:
                    distance = DigitalTwinService._hamming_distance(scan_hash, ref_hash)
                    similarity = max(0.0, 1.0 - (distance / 64.0))
                    if similarity > ah_best:
                        ah_best = similarity
            best = (best * 0.7) + (ah_best * 0.3)
        return best, best_distance

    @staticmethod
    def _reference_fingerprint_for_oeuvre(oeuvre: Oeuvre) -> str:
        """Build deterministic fingerprint for oeuvre reference image or metadata."""
        # Best case: local uploaded image.
        if oeuvre.image_url and oeuvre.image_url.startswith("/uploads/"):
            local_path = oeuvre.image_url.lstrip("/")
            if os.path.exists(local_path):
                try:
                    with open(local_path, "rb") as f:
                        return DigitalTwinService._dhash_from_image_bytes(f.read())
                except Exception:
                    pass

        # Fallback if image is remote/non-local: deterministic metadata hash.
        payload = (
            f"{oeuvre.title}|{oeuvre.description}|{oeuvre.materials or ''}|"
            f"{oeuvre.dimensions or ''}|{oeuvre.weight or ''}|{oeuvre.price or ''}"
        )
        return hashlib.sha256(payload.encode("utf-8")).hexdigest()[:16]

    @staticmethod
    def _ledger_path() -> str:
        ledger_dir = os.path.join(DigitalTwinService._uploads_root(), "blockchain")
        os.makedirs(ledger_dir, exist_ok=True)
        return os.path.join(ledger_dir, "ledger.json")

    @staticmethod
    def _load_ledger() -> list[dict]:
        path = DigitalTwinService._ledger_path()
        if not os.path.exists(path):
            return []
        try:
            with open(path, "r", encoding="utf-8") as f:
                data = json.load(f)
            if isinstance(data, list):
                return data
        except Exception:
            pass
        return []

    @staticmethod
    def _save_ledger(entries: list[dict]) -> None:
        path = DigitalTwinService._ledger_path()
        with open(path, "w", encoding="utf-8") as f:
            json.dump(entries, f, ensure_ascii=False, indent=2)

    @staticmethod
    def _ensure_twin_on_chain(oeuvre: Oeuvre, reference_fingerprint: str) -> dict:
        """Register/get the digital twin entry in simulated blockchain ledger."""
        entries = DigitalTwinService._load_ledger()
        existing = next((e for e in entries if e.get("oeuvre_id") == oeuvre.id), None)
        if existing:
            return existing

        tx_seed = f"{oeuvre.id}:{oeuvre.blockchain_hash}:{reference_fingerprint}"
        tx_hash = hashlib.sha256(tx_seed.encode("utf-8")).hexdigest()
        block_number = 1_000_000 + len(entries) + 1
        token_id = f"AT-CI-{oeuvre.id:06d}"

        entry = {
            "oeuvre_id": oeuvre.id,
            "token_id": token_id,
            "block_number": block_number,
            "tx_hash": tx_hash,
            "reference_fingerprint": reference_fingerprint,
            "registered_at": datetime.now(timezone.utc).isoformat(),
        }
        entries.append(entry)
        DigitalTwinService._save_ledger(entries)
        return entry

    @staticmethod
    def _save_scan_file(user_id: int, image_bytes: bytes, original_filename: str) -> str:
        safe = DigitalTwinService._safe_filename(original_filename)
        stamp = datetime.now(timezone.utc).strftime("%Y%m%d%H%M%S")
        ext = safe.rsplit(".", 1)[-1].lower() if "." in safe else "jpg"
        filename = f"{stamp}_{hashlib.sha1(image_bytes).hexdigest()[:8]}.{ext}"
        rel_dir = os.path.join("uploads", "scans", str(user_id))
        os.makedirs(rel_dir, exist_ok=True)
        rel_path = os.path.join(rel_dir, filename)
        with open(rel_path, "wb") as f:
            f.write(image_bytes)
        return rel_path

    @staticmethod
    def verify_scan_against_catalog(
        db: Session,
        user_id: int,
        image_bytes: bytes,
        original_filename: str,
    ) -> dict:
        scanned_image_path = DigitalTwinService._save_scan_file(user_id, image_bytes, original_filename)
        scanned_image_url = DigitalTwinService._to_public_upload_url(scanned_image_path)
        scan_signature = DigitalTwinService._build_image_signature(image_bytes)
        scanned_fingerprint = scan_signature.get("primary", "")

        oeuvres = db.query(Oeuvre).filter(Oeuvre.is_authentic == True).all()
        if not oeuvres:
            verification = Verification(
                user_id=user_id,
                scanned_image_url=scanned_image_url,
                blockchain_verified=False,
                status=VerificationStatus.REJECTED,
                confidence_score=0.0,
                verification_result="Aucune œuvre certifiée n'est disponible dans le registre.",
            )
            db.add(verification)
            db.commit()
            db.refresh(verification)
            return {
                "productTitle": "Unknown Artifact",
                "verifiedBy": "Akwaba Trust Blockchain Registry",
                "confidenceScore": 0.0,
                "nftCertificateId": "N/A",
                "provenanceLabel": "REGISTRE",
                "provenanceValue": "AUCUNE OEUVRE CERTIFIEE",
                "isVerified": False,
                "scanImageUrl": scanned_image_url,
                "verificationId": verification.id,
            }

        best = None
        best_similarity = -1.0
        second_best_similarity = -1.0
        best_distance = 64
        best_ref_fp = ""
        best_ref_id: Optional[int] = None
        for oeuvre in oeuvres:
            references = (
                db.query(OeuvreReferenceImage)
                .filter(OeuvreReferenceImage.oeuvre_id == oeuvre.id)
                .all()
            )

            fingerprints: list[tuple[list[str], list[str], Optional[int], str]] = []
            for ref in references:
                ref_dhashes, ref_ahashes = DigitalTwinService._extract_ref_hash_sets(ref)
                # Backfill older references created before multi-hash support.
                if ref_dhashes and not ref_ahashes:
                    computed = DigitalTwinService._signature_from_local_upload_url(ref.image_url)
                    if computed:
                        ref_dhashes = list(dict.fromkeys(computed.get("dhashes", ref_dhashes) + ref_dhashes))
                        ref_ahashes = computed.get("ahashes", [])
                        try:
                            ref.fingerprint = computed.get("primary", ref.fingerprint)
                            ref.embedding_json = json.dumps(
                                {
                                    "fingerprint": ref.fingerprint,
                                    "dhashes": ref_dhashes,
                                    "ahashes": ref_ahashes,
                                    "version": 2,
                                }
                            )
                        except Exception:
                            pass
                if ref_dhashes:
                    fingerprints.append((ref_dhashes, ref_ahashes, ref.id, ref_dhashes[0]))
            if not fingerprints:
                fallback = DigitalTwinService._reference_fingerprint_for_oeuvre(oeuvre)
                fingerprints.append(([fallback], [], None, fallback))

            for ref_dhashes, ref_ahashes, ref_id, ref_primary in fingerprints:
                similarity, distance = DigitalTwinService._best_similarity(
                    scan_signature,
                    ref_dhashes,
                    ref_ahashes,
                )
                if similarity > best_similarity:
                    second_best_similarity = best_similarity
                    best_similarity = similarity
                    best_distance = distance
                    best = oeuvre
                    best_ref_fp = ref_primary
                    best_ref_id = ref_id
                elif similarity > second_best_similarity:
                    second_best_similarity = similarity

        assert best is not None
        # Keep validation strict to avoid false positives (e.g. random object mapped to a known artwork).
        # A match is accepted only when both similarity and distance are strong enough.
        strong_threshold = 0.80
        medium_threshold = 0.74
        min_gap = 0.10
        max_distance = 16
        is_verified = (
            (best_similarity >= strong_threshold and best_distance <= max_distance)
            or (
                best_similarity >= medium_threshold
                and (best_similarity - second_best_similarity) >= min_gap
                and best_distance <= max_distance
            )
        )
        chain_entry = DigitalTwinService._ensure_twin_on_chain(best, best_ref_fp) if is_verified else None

        confidence = round(best_similarity, 4)
        status = VerificationStatus.VERIFIED if is_verified else VerificationStatus.REJECTED
        message = (
            f"Objet authentifié. Correspondance trouvée dans la blockchain (distance={best_distance}/64)."
            if is_verified
            else f"Objet non authentique ou non enregistré. Aucune correspondance fiable (distance={best_distance}/64)."
        )

        verification = Verification(
            user_id=user_id,
            oeuvre_id=best.id if is_verified else None,
            scanned_image_url=scanned_image_url,
            blockchain_verified=is_verified,
            status=status,
            confidence_score=confidence,
            verification_result=message,
        )
        db.add(verification)
        db.add(
            UserEvent(
                user_id=user_id,
                entity_type="oeuvre",
                entity_id=best.id,
                event_type="scan_verify_success" if is_verified else "scan_verify_reject",
                score=confidence,
                metadata_json=json.dumps(
                    {
                        "distance": best_distance,
                        "reference_id": best_ref_id,
                        "scanned_fingerprint": scanned_fingerprint,
                    }
                ),
            )
        )
        # Persist backfilled reference signatures if any were enriched.
        db.commit()
        db.refresh(verification)

        return {
            "productTitle": best.title if is_verified else "Objet non reconnu",
            "verifiedBy": "Akwaba Trust Blockchain Registry",
            "confidenceScore": confidence,
            "secondBestScore": round(max(0.0, second_best_similarity), 4),
            "nftCertificateId": chain_entry["token_id"] if chain_entry else "N/A",
            "provenanceLabel": "PROVENANCE",
            "provenanceValue": (best.artisan.full_name if getattr(best, "artisan", None) else "Artisan certifié")
            if is_verified
            else "AUCUNE PREUVE BLOKCHAIN",
            "isVerified": is_verified,
            "blockchainHash": best.blockchain_hash if is_verified else None,
            "txHash": chain_entry["tx_hash"] if chain_entry else None,
            "blockNumber": chain_entry["block_number"] if chain_entry else None,
            "distance": best_distance,
            "matchedOeuvreId": best.id if is_verified else None,
            "matchedReferenceId": best_ref_id if is_verified else None,
            "matchedImageUrl": best.image_url if is_verified else None,
            "scanImageUrl": scanned_image_url,
            "verificationId": verification.id,
            "verificationResult": message,
        }

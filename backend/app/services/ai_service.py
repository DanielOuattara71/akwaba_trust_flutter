import json
import hashlib
import math
import os
import subprocess
import struct
import sys
import unicodedata
import urllib.parse
import urllib.request
import wave
from datetime import datetime, timedelta, timezone
from typing import List, Optional

from sqlalchemy import desc
from sqlalchemy.orm import Session

from ..config import settings
from ..models import Destination, UserEvent, UserInterest


class AIService:
    INTEREST_CATEGORY_MAP = {
        "artisanal": {"artisanal", "cultural"},
        "gastronomy": {"cultural"},
        "festivals": {"cultural", "historical"},
        "history": {"historical"},
        "nature": {"natural"},
    }

    EVENT_WEIGHTS = {
        "click": 1.0,
        "view": 1.2,
        "favorite": 2.0,
        "visit": 2.5,
        "audio_play": 1.3,
    }

    LANGUAGE_LABELS = {
        "fr": "Français",
        "en": "English",
        "baoule": "Baoulé",
        "dioula": "Dioula",
    }
    EDGE_TTS_VOICE_BY_LANG = {
        "fr": "fr-FR-HenriNeural",
        "en": "en-US-ChristopherNeural",
        "baoule": "fr-FR-HenriNeural",
        "dioula": "fr-FR-HenriNeural",
    }

    @staticmethod
    def _generate_demo_wav(path: str, frequency_hz: int = 440, duration_sec: float = 2.0) -> None:
        os.makedirs(os.path.dirname(path), exist_ok=True)
        if os.path.exists(path):
            return

        sample_rate = 22050
        amplitude = 32767 * 0.2
        total_frames = int(sample_rate * duration_sec)

        with wave.open(path, "w") as wav_file:
            wav_file.setnchannels(1)
            wav_file.setsampwidth(2)
            wav_file.setframerate(sample_rate)

            for i in range(total_frames):
                sample = amplitude * math.sin(2 * math.pi * frequency_hz * (i / sample_rate))
                wav_file.writeframesraw(struct.pack("<h", int(sample)))

    @staticmethod
    def _ensure_demo_voice_files() -> dict:
        audio_dir = os.path.join(settings.UPLOAD_DIR, "voice_notes")
        filenames = {
            "fr": "fr_demo.wav",
            "en": "en_demo.wav",
            "baoule": "baoule_demo.wav",
            "dioula": "dioula_demo.wav",
        }
        frequencies = {
            "fr": 440,
            "en": 520,
            "baoule": 620,
            "dioula": 720,
        }

        for key, filename in filenames.items():
            AIService._generate_demo_wav(
                os.path.join(audio_dir, filename),
                frequency_hz=frequencies[key],
                duration_sec=2.4,
            )

        return {
            key: f"{settings.BACKEND_PUBLIC_BASE_URL}/uploads/voice_notes/{filename}"
            for key, filename in filenames.items()
        }

    @staticmethod
    def _public_upload_url(relative_path: str) -> str:
        normalized = relative_path.strip("/").replace("\\", "/")
        return f"{settings.BACKEND_PUBLIC_BASE_URL}/{normalized}"

    @staticmethod
    def _find_human_recording(destination_id: int, lang: str) -> Optional[str]:
        candidates = [
            os.path.join(settings.UPLOAD_DIR, "voice_notes", "human", f"destination_{destination_id}_{lang}.mp3"),
            os.path.join(settings.UPLOAD_DIR, "voice_notes", "human", f"destination_{destination_id}_{lang}.wav"),
            os.path.join(settings.UPLOAD_DIR, "voice_notes", "human", f"destination_{destination_id}.mp3"),
            os.path.join(settings.UPLOAD_DIR, "voice_notes", "human", f"destination_{destination_id}.wav"),
        ]
        for path in candidates:
            if os.path.exists(path):
                return AIService._public_upload_url(path)
        return None

    @staticmethod
    def _render_story_text_for_voice(destination: Destination, lang: str) -> str:
        payload = AIService.build_story_from_destination(destination, lang)
        paragraphs = payload.get("paragraphs", [])
        return " ".join([p for p in paragraphs if p]).strip()

    @staticmethod
    def _generate_tts_with_edge_tts(text: str, lang: str, destination_id: int) -> Optional[str]:
        text = (text or "").strip()
        if not text:
            return None

        voice = AIService.EDGE_TTS_VOICE_BY_LANG.get(lang, AIService.EDGE_TTS_VOICE_BY_LANG["fr"])
        digest = hashlib.sha1(f"{destination_id}:{lang}:{text}".encode("utf-8")).hexdigest()[:12]
        out_dir = os.path.join(settings.UPLOAD_DIR, "voice_notes", "generated")
        os.makedirs(out_dir, exist_ok=True)
        out_path = os.path.join(out_dir, f"destination_{destination_id}_{lang}_{digest}.mp3")

        if os.path.exists(out_path):
            return AIService._public_upload_url(out_path)

        cmd = [
            sys.executable,
            "-m",
            "edge_tts",
            "--text",
            text,
            "--voice",
            voice,
            "--rate",
            "-10%",
            "--pitch",
            "-8Hz",
            "--write-media",
            out_path,
        ]
        try:
            subprocess.run(cmd, check=True, capture_output=True, text=True)
        except Exception:
            return None

        if os.path.exists(out_path):
            return AIService._public_upload_url(out_path)
        return None

    @staticmethod
    def _generate_tts_with_ffmpeg_flite(text: str, lang: str, destination_id: int) -> Optional[str]:
        text = (text or "").strip()
        if not text:
            return None

        ascii_text = (
            unicodedata.normalize("NFKD", text)
            .encode("ascii", "ignore")
            .decode("ascii")
        )
        ascii_text = " ".join(ascii_text.replace("'", " ").replace(":", " ").split())
        if not ascii_text:
            return None
        ascii_text = ascii_text[:600]

        voice_by_lang = {
            "fr": "kal",
            "en": "kal",
            "baoule": "kal",
            "dioula": "kal",
        }
        voice = voice_by_lang.get(lang, "kal")

        digest = hashlib.sha1(f"flite:{destination_id}:{lang}:{ascii_text}".encode("utf-8")).hexdigest()[:12]
        out_dir = os.path.join(settings.UPLOAD_DIR, "voice_notes", "generated")
        os.makedirs(out_dir, exist_ok=True)
        out_path = os.path.join(out_dir, f"destination_{destination_id}_{lang}_{digest}_flite.wav")

        if os.path.exists(out_path):
            return AIService._public_upload_url(out_path)

        filter_expr = f"flite=text='{ascii_text}':voice={voice}"
        cmd = [
            "ffmpeg",
            "-y",
            "-f",
            "lavfi",
            "-i",
            filter_expr,
            "-ar",
            "22050",
            "-ac",
            "1",
            out_path,
        ]
        try:
            subprocess.run(cmd, check=True, capture_output=True, text=True)
        except Exception:
            return None

        if os.path.exists(out_path):
            return AIService._public_upload_url(out_path)
        return None

    @staticmethod
    def _generate_tts_with_google_translate(text: str, lang: str, destination_id: int) -> Optional[str]:
        text = (text or "").strip()
        if not text:
            return None

        # Keep short to avoid request limits on unofficial endpoint.
        cleaned_text = " ".join(text.split())[:180]
        if not cleaned_text:
            return None

        lang_map = {
            "fr": "fr",
            "en": "en",
            "baoule": "fr",
            "dioula": "fr",
        }
        tl = lang_map.get(lang, "fr")

        digest = hashlib.sha1(f"gtts:{destination_id}:{lang}:{cleaned_text}".encode("utf-8")).hexdigest()[:12]
        out_dir = os.path.join(settings.UPLOAD_DIR, "voice_notes", "generated")
        os.makedirs(out_dir, exist_ok=True)
        out_path = os.path.join(out_dir, f"destination_{destination_id}_{lang}_{digest}_gtts.mp3")

        if os.path.exists(out_path):
            return AIService._public_upload_url(out_path)

        query = urllib.parse.urlencode(
            {
                "ie": "UTF-8",
                "client": "tw-ob",
                "tl": tl,
                "q": cleaned_text,
            }
        )
        url = f"https://translate.googleapis.com/translate_tts?{query}"
        req = urllib.request.Request(
            url,
            headers={
                "User-Agent": "Mozilla/5.0",
                "Accept": "audio/mpeg",
            },
        )
        try:
            with urllib.request.urlopen(req, timeout=10) as response:
                content = response.read()
            if not content:
                return None
            with open(out_path, "wb") as f:
                f.write(content)
        except Exception:
            return None

        if os.path.exists(out_path):
            return AIService._public_upload_url(out_path)
        return None

    @staticmethod
    def _serialize_destination(destination: Destination) -> dict:
        return {
            "id": destination.id,
            "title": destination.title,
            "description": destination.description,
            "category": destination.category.value if hasattr(destination.category, "value") else str(destination.category),
            "location_lat": destination.location_lat,
            "location_lng": destination.location_lng,
            "address": destination.address,
            "region": destination.region,
            "country": destination.country,
            "image_url": destination.image_url,
            "rating": destination.rating,
            "visit_duration": destination.visit_duration,
            "entry_fee": destination.entry_fee,
            "is_featured": destination.is_featured,
            "is_active": destination.is_active,
            "owner_id": destination.owner_id,
            "created_at": destination.created_at,
        }

    @staticmethod
    def set_user_interests(db: Session, user_id: int, interests: List[str]) -> List[UserInterest]:
        db.query(UserInterest).filter(UserInterest.user_id == user_id).delete()
        records: List[UserInterest] = []
        for interest in interests:
            if not interest:
                continue
            item = UserInterest(
                user_id=user_id,
                interest_tag=interest.strip().lower(),
                weight=1.0,
            )
            db.add(item)
            records.append(item)
        db.commit()
        return records

    @staticmethod
    def track_event(
        db: Session,
        entity_type: str,
        entity_id: int,
        event_type: str,
        user_id: Optional[int] = None,
        score: float = 1.0,
        metadata: Optional[dict] = None,
    ) -> UserEvent:
        event = UserEvent(
            user_id=user_id,
            entity_type=entity_type,
            entity_id=entity_id,
            event_type=event_type,
            score=score,
            metadata_json=json.dumps(metadata or {}),
        )
        db.add(event)
        db.commit()
        db.refresh(event)
        return event

    @staticmethod
    def _interest_score(destination: Destination, interests: List[UserInterest]) -> float:
        if not interests:
            return 0.4

        text_blob = f"{destination.title} {destination.description} {destination.region}".lower()
        category = destination.category.value if hasattr(destination.category, "value") else str(destination.category)

        score = 0.0
        for interest in interests:
            tag = interest.interest_tag
            if tag in text_blob:
                score += 1.0 * interest.weight
            mapped_cats = AIService.INTEREST_CATEGORY_MAP.get(tag, set())
            if category in mapped_cats:
                score += 1.5 * interest.weight
        return min(score / max(len(interests), 1), 2.0)

    @staticmethod
    def _event_score(db: Session, destination_id: int, days: int = 14) -> float:
        cutoff = datetime.now(timezone.utc) - timedelta(days=days)
        events = db.query(UserEvent).filter(
            UserEvent.entity_type == "destination",
            UserEvent.entity_id == destination_id,
            UserEvent.created_at >= cutoff,
        ).all()
        if not events:
            return 0.0
        weighted = 0.0
        for event in events:
            weighted += AIService.EVENT_WEIGHTS.get(event.event_type, 1.0) * (event.score or 1.0)
        return min(weighted / 20.0, 2.5)

    @staticmethod
    def get_recommendations(db: Session, user_id: Optional[int] = None, limit: int = 10) -> List[dict]:
        destinations = db.query(Destination).filter(Destination.is_active == True).all()
        interests: List[UserInterest] = []
        if user_id:
            interests = db.query(UserInterest).filter(UserInterest.user_id == user_id).all()

        ranked = []
        for d in destinations:
            interest_score = AIService._interest_score(d, interests)
            popularity_score = min((d.rating or 0) / 2.0, 2.5)
            featured_score = 0.8 if d.is_featured else 0.0
            trend_score = AIService._event_score(db, d.id)
            final_score = (
                0.45 * interest_score
                + 0.25 * popularity_score
                + 0.15 * featured_score
                + 0.15 * trend_score
            )
            ranked.append((final_score, d))

        ranked.sort(key=lambda x: x[0], reverse=True)
        items = []
        for score, destination in ranked[:limit]:
            payload = AIService._serialize_destination(destination)
            payload["ai_score"] = round(score, 3)
            payload["ai_reason"] = "High relevance to your interests and current tourism momentum."
            items.append(payload)
        return items

    @staticmethod
    def get_trending_hidden_gems(db: Session, limit: int = 10) -> List[dict]:
        destinations = db.query(Destination).filter(Destination.is_active == True).all()
        ranked = []
        for d in destinations:
            trend = AIService._event_score(db, d.id, days=7)
            base = min((d.rating or 0) / 2.5, 2.0)
            freshness = 0.4 if d.is_featured else 0.1
            score = 0.6 * trend + 0.3 * base + 0.1 * freshness
            ranked.append((score, d))
        ranked.sort(key=lambda x: x[0], reverse=True)
        return [AIService._serialize_destination(item) for _, item in ranked[:limit]]

    @staticmethod
    def build_story_from_destination(destination: Destination, lang: str = "fr") -> dict:
        title = destination.title
        region = destination.region
        category = destination.category.value if hasattr(destination.category, "value") else str(destination.category)
        description = destination.description

        normalized_lang = (lang or "fr").strip().lower()
        if normalized_lang not in AIService.LANGUAGE_LABELS:
            normalized_lang = "fr"

        if normalized_lang == "fr":
            if "basilique" in title.lower() and "yamoussoukro" in description.lower() + " " + region.lower():
                paragraphs = [
                    "Quand le soleil se lève sur Yamoussoukro, la Basilique Notre-Dame de la Paix apparaît comme un palais de lumière posé au cœur de la ville.",
                    "Ses dômes majestueux, ses colonnes immenses et ses vitraux éclatants racontent l'ambition d'un peuple qui a voulu inscrire sa foi et son histoire dans la pierre.",
                    "En entrant ici, on ne visite pas seulement un monument: on ressent le silence, la grandeur et l'émotion d'un lieu qui marque les esprits pour toute une vie.",
                ]
            else:
                paragraphs = [
                    f"Au cœur de {region}, {title} se révèle comme une expérience {category} incontournable pour tout voyageur en quête d'émotion authentique.",
                    f"{description} Ici, chaque pierre, chaque geste et chaque récit local composent une mémoire vivante qui traverse les générations.",
                    "Venir sur ce site, c'est vivre la Côte d'Ivoire de l'intérieur: rencontrer ses voix, ressentir ses traditions et repartir avec une histoire que l'on raconte encore longtemps après le voyage.",
                ]
        elif normalized_lang == "en":
            paragraphs = [
                f"In the heart of {region}, {title} is a must-see {category} destination for travelers seeking authentic emotion.",
                f"{description} Every landmark and local ritual here carries stories that have been passed down for generations.",
                "This is more than a visit. It is an immersion into living Ivorian heritage, where culture, people, and memory come together in a way you will remember long after your trip.",
            ]
        else:
            paragraphs = [
                f"{title} ({region}) est une destination {category} majeure, très appréciée pour la richesse de son héritage vivant.",
                f"{description} Pour cette version de test, l'histoire détaillée en {AIService.LANGUAGE_LABELS.get(normalized_lang, normalized_lang)} est en cours d'enrichissement.",
                "Vous pouvez déjà écouter la note vocale de démonstration, puis repasser en français ou en anglais pour lire la narration complète.",
            ]

        return {
            "destination_id": destination.id,
            "lang": normalized_lang,
            "language_label": AIService.LANGUAGE_LABELS.get(normalized_lang, normalized_lang),
            "available_languages": list(AIService.LANGUAGE_LABELS.keys()),
            "title": title,
            "paragraphs": paragraphs,
        }

    @staticmethod
    def build_story(db: Session, destination_id: int, lang: str = "fr") -> dict:
        destination = db.query(Destination).filter(Destination.id == destination_id).first()
        if not destination:
            return {}
        return AIService.build_story_from_destination(destination, lang)

    @staticmethod
    def get_voice_note(db: Session, destination_id: int, lang: str = "fr") -> dict:
        key = (lang or "fr").lower()
        destination = db.query(Destination).filter(Destination.id == destination_id).first()
        if not destination:
            return {}

        human_url = AIService._find_human_recording(destination_id, key)
        if human_url:
            return {
                "destination_id": destination_id,
                "lang": key if key in AIService.LANGUAGE_LABELS else "fr",
                "audio_url": human_url,
                "speaker_name": "Chef de village / Artisan (enregistré)",
                "is_ai_voice": False,
                "voice_source": "human_recording",
                "available_languages": list(AIService.LANGUAGE_LABELS.keys()),
            }

        story_text = AIService._render_story_text_for_voice(destination, key)
        generated_url = AIService._generate_tts_with_edge_tts(story_text, key, destination_id)
        voice_source = "edge_tts"

        if not generated_url:
            generated_url = AIService._generate_tts_with_google_translate(story_text, key, destination_id)
            voice_source = "google_tts"

        if not generated_url:
            generated_url = AIService._generate_tts_with_ffmpeg_flite(story_text, key, destination_id)
            voice_source = "ffmpeg_flite"

        if not generated_url:
            sample_by_lang = AIService._ensure_demo_voice_files()
            generated_url = sample_by_lang.get(key, sample_by_lang["fr"])
            voice_source = "demo_tone"

        return {
            "destination_id": destination_id,
            "lang": key if key in AIService.LANGUAGE_LABELS else "fr",
            "audio_url": generated_url,
            "speaker_name": (
                "Conteur local (français)"
                if voice_source in {"edge_tts", "google_tts"}
                else "Conteur local (voix de démonstration)"
                if voice_source == "ffmpeg_flite"
                else "Voix de secours"
            ),
            "is_ai_voice": True,
            "voice_source": voice_source,
            "available_languages": list(AIService.LANGUAGE_LABELS.keys()),
        }

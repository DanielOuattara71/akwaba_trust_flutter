import hashlib
import uuid
from typing import Optional, List
from sqlalchemy.orm import Session
from ..models import Oeuvre, Verification, User, VerificationStatus
from ..schemas import OeuvreCreate, OeuvreUpdate, VerificationCreate
from .auth_service import AuthService

class OeuvreService:
    
    @staticmethod
    def create_oeuvre(db: Session, oeuvre: OeuvreCreate, artisan_id: int) -> Oeuvre:
        """Crée une nouvelle œuvre avec hash blockchain"""
        # Générer un hash unique pour la blockchain
        blockchain_hash = OeuvreService._generate_blockchain_hash(oeuvre.dict(), artisan_id)
        
        db_oeuvre = Oeuvre(
            **oeuvre.dict(),
            artisan_id=artisan_id,
            blockchain_hash=blockchain_hash
        )
        db.add(db_oeuvre)
        db.commit()
        db.refresh(db_oeuvre)
        return db_oeuvre
    
    @staticmethod
    def get_oeuvre(db: Session, oeuvre_id: int) -> Optional[Oeuvre]:
        """Récupère une œuvre par son ID"""
        return db.query(Oeuvre).filter(Oeuvre.id == oeuvre_id).first()
    
    @staticmethod
    def get_oeuvre_by_hash(db: Session, blockchain_hash: str) -> Optional[Oeuvre]:
        """Récupère une œuvre par son hash blockchain"""
        return db.query(Oeuvre).filter(Oeuvre.blockchain_hash == blockchain_hash).first()
    
    @staticmethod
    def get_oeuvres_by_artisan(db: Session, artisan_id: int, skip: int = 0, limit: int = 100) -> tuple[List[Oeuvre], int]:
        """Récupère les œuvres d'un artisan"""
        query = db.query(Oeuvre).filter(Oeuvre.artisan_id == artisan_id)
        total = query.count()
        oeuvres = query.offset(skip).limit(limit).all()
        return oeuvres, total
    
    @staticmethod
    def get_all_oeuvres(db: Session, skip: int = 0, limit: int = 100, for_sale: Optional[bool] = None) -> tuple[List[Oeuvre], int]:
        """Récupère toutes les œuvres"""
        query = db.query(Oeuvre)
        
        if for_sale is not None:
            query = query.filter(Oeuvre.is_for_sale == for_sale)
        
        total = query.count()
        oeuvres = query.order_by(Oeuvre.created_at.desc()).offset(skip).limit(limit).all()
        return oeuvres, total
    
    @staticmethod
    def update_oeuvre(db: Session, oeuvre_id: int, oeuvre: OeuvreUpdate) -> Optional[Oeuvre]:
        """Met à jour une œuvre"""
        db_oeuvre = db.query(Oeuvre).filter(Oeuvre.id == oeuvre_id).first()
        if not db_oeuvre:
            return None
        
        update_data = oeuvre.dict(exclude_unset=True)
        for field, value in update_data.items():
            setattr(db_oeuvre, field, value)
        
        db.commit()
        db.refresh(db_oeuvre)
        return db_oeuvre
    
    @staticmethod
    def delete_oeuvre(db: Session, oeuvre_id: int) -> bool:
        """Supprime une œuvre"""
        db_oeuvre = db.query(Oeuvre).filter(Oeuvre.id == oeuvre_id).first()
        if not db_oeuvre:
            return False
        
        db.delete(db_oeuvre)
        db.commit()
        return True
    
    @staticmethod
    def _generate_blockchain_hash(oeuvre_data: dict, artisan_id: int) -> str:
        """Génère un hash unique pour la blockchain"""
        # Créer une chaîne unique avec les données de l'œuvre
        hash_string = f"{oeuvre_data.get('title')}{oeuvre_data.get('description')}{artisan_id}{uuid.uuid4()}"
        return hashlib.sha256(hash_string.encode()).hexdigest()

class VerificationService:
    
    @staticmethod
    def create_verification(db: Session, verification: VerificationCreate, user_id: int) -> Verification:
        """Crée une nouvelle demande de vérification"""
        db_verification = Verification(**verification.dict(), user_id=user_id)
        db.add(db_verification)
        db.commit()
        db.refresh(db_verification)
        
        # Lancer la vérification asynchrone
        VerificationService._process_verification(db, db_verification)
        
        return db_verification
    
    @staticmethod
    def get_verification(db: Session, verification_id: int) -> Optional[Verification]:
        """Récupère une vérification par son ID"""
        return db.query(Verification).filter(Verification.id == verification_id).first()
    
    @staticmethod
    def get_user_verifications(db: Session, user_id: int, skip: int = 0, limit: int = 50) -> List[Verification]:
        """Récupère les vérifications d'un utilisateur"""
        return db.query(Verification).filter(
            Verification.user_id == user_id
        ).order_by(Verification.created_at.desc()).offset(skip).limit(limit).all()
    
    @staticmethod
    def verify_oeuvre_by_scan(db: Session, oeuvre_id: int, user_id: int, scanned_image_url: str) -> Verification:
        """Vérifie une œuvre par scan"""
        # Créer la demande de vérification
        verification = VerificationCreate(
            oeuvre_id=oeuvre_id,
            scanned_image_url=scanned_image_url
        )
        
        return VerificationService.create_verification(db, verification, user_id)
    
    @staticmethod
    def _process_verification(db: Session, verification: Verification):
        """Traite la vérification (simulation de vérification blockchain)"""
        # Simuler une vérification blockchain
        # Dans une vraie implémentation, cela impliquerait:
        # 1. Analyse de l'image scannée
        # 2. Vérification sur la blockchain
        # 3. Calcul du score de confiance
        
        confidence_score = 0.95  # Simulation d'un score élevé
        verification_result = "Authenticité vérifiée avec succès sur la blockchain"
        
        # Mettre à jour la vérification
        verification.status = VerificationStatus.VERIFIED
        verification.blockchain_verified = True
        verification.confidence_score = confidence_score
        verification.verification_result = verification_result
        
        db.commit()
    
    @staticmethod
    def verify_blockchain_hash(blockchain_hash: str) -> bool:
        """Vérifie si un hash existe sur la blockchain (simulation)"""
        # Dans une vraie implémentation, cela vérifierait sur la blockchain Ethereum
        # Pour l'instant, on simule en vérifiant si le hash est valide
        return len(blockchain_hash) == 64 and all(c in '0123456789abcdef' for c in blockchain_hash.lower())

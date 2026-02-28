from typing import List, Optional
from sqlalchemy.orm import Session
from ..models import TokenTransaction, User
from ..schemas import TokenTransactionResponse

class TokenService:
    
    @staticmethod
    def earn_tokens(db: Session, user_id: int, amount: float, description: str, related_entity_id: Optional[int] = None) -> TokenTransaction:
        """Ajoute des tokens à un utilisateur"""
        # Créer la transaction
        transaction = TokenTransaction(
            user_id=user_id,
            amount=amount,
            transaction_type="earned",
            description=description,
            related_entity_id=related_entity_id
        )
        db.add(transaction)
        
        # Mettre à jour le solde de l'utilisateur
        user = db.query(User).filter(User.id == user_id).first()
        if user:
            user.tokens_balance += amount
        
        db.commit()
        db.refresh(transaction)
        return transaction
    
    @staticmethod
    def spend_tokens(db: Session, user_id: int, amount: float, description: str, related_entity_id: Optional[int] = None) -> Optional[TokenTransaction]:
        """Dépense des tokens d'un utilisateur"""
        user = db.query(User).filter(User.id == user_id).first()
        if not user or user.tokens_balance < amount:
            return None
        
        # Créer la transaction
        transaction = TokenTransaction(
            user_id=user_id,
            amount=-amount,  # Négatif pour les dépenses
            transaction_type="spent",
            description=description,
            related_entity_id=related_entity_id
        )
        db.add(transaction)
        
        # Mettre à jour le solde de l'utilisateur
        user.tokens_balance -= amount
        
        db.commit()
        db.refresh(transaction)
        return transaction
    
    @staticmethod
    def reward_tokens(db: Session, user_id: int, amount: float, description: str, related_entity_id: Optional[int] = None) -> TokenTransaction:
        """Récompense des tokens à un utilisateur (bonus, récompenses)"""
        transaction = TokenTransaction(
            user_id=user_id,
            amount=amount,
            transaction_type="reward",
            description=description,
            related_entity_id=related_entity_id
        )
        db.add(transaction)
        
        # Mettre à jour le solde de l'utilisateur
        user = db.query(User).filter(User.id == user_id).first()
        if user:
            user.tokens_balance += amount
        
        db.commit()
        db.refresh(transaction)
        return transaction
    
    @staticmethod
    def get_user_transactions(db: Session, user_id: int, skip: int = 0, limit: int = 50) -> List[TokenTransaction]:
        """Récupère l'historique des transactions d'un utilisateur"""
        return db.query(TokenTransaction).filter(
            TokenTransaction.user_id == user_id
        ).order_by(TokenTransaction.created_at.desc()).offset(skip).limit(limit).all()
    
    @staticmethod
    def get_user_balance(db: Session, user_id: int) -> float:
        """Récupère le solde de tokens d'un utilisateur"""
        user = db.query(User).filter(User.id == user_id).first()
        return user.tokens_balance if user else 0.0
    
    @staticmethod
    def can_afford(db: Session, user_id: int, amount: float) -> bool:
        """Vérifie si un utilisateur peut se permettre une dépense"""
        balance = TokenService.get_user_balance(db, user_id)
        return balance >= amount
    
    @staticmethod
    def award_visit_tokens(db: Session, user_id: int, destination_id: int) -> TokenTransaction:
        """Récompense des tokens pour la visite d'une destination"""
        return TokenService.reward_tokens(
            db, 
            user_id, 
            5.0,  # 5 tokens par visite
            f"Récompense pour la visite de la destination #{destination_id}",
            destination_id
        )
    
    @staticmethod
    def award_review_tokens(db: Session, user_id: int, destination_id: int) -> TokenTransaction:
        """Récompense des tokens pour avoir laissé un avis"""
        return TokenService.reward_tokens(
            db,
            user_id,
            2.0,  # 2 tokens par avis
            f"Récompense pour l'avis sur la destination #{destination_id}",
            destination_id
        )
    
    @staticmethod
    def award_verification_tokens(db: Session, user_id: int, oeuvre_id: int) -> TokenTransaction:
        """Récompense des tokens pour la vérification d'une œuvre"""
        return TokenService.reward_tokens(
            db,
            user_id,
            3.0,  # 3 tokens par vérification
            f"Récompense pour la vérification de l'œuvre #{oeuvre_id}",
            oeuvre_id
        )

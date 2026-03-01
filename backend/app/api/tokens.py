from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from typing import List
from ..database import get_db
from ..services.token_service import TokenService
from ..schemas import TokenTransactionResponse, APIResponse
from .auth import get_current_user
from ..models import User, UserRole

router = APIRouter(prefix="/tokens", tags=["tokens"])

@router.get("/balance")
async def get_token_balance(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Récupérer le solde de tokens de l'utilisateur"""
    balance = TokenService.get_user_balance(db, current_user.id)
    return {"balance": balance, "user_id": current_user.id}

@router.get("/transactions", response_model=List[TokenTransactionResponse])
async def get_token_transactions(
    skip: int = 0,
    limit: int = 50,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Récupérer l'historique des transactions de tokens"""
    transactions = TokenService.get_user_transactions(db, current_user.id, skip, limit)
    return transactions

@router.post("/spend")
async def spend_tokens(
    amount: float,
    description: str,
    related_entity_id: int = None,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Dépenser des tokens"""
    if amount <= 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Amount must be positive"
        )
    
    transaction = TokenService.spend_tokens(
        db, 
        current_user.id, 
        amount, 
        description, 
        related_entity_id
    )
    
    if not transaction:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Insufficient token balance"
        )
    
    return {
        "message": "Tokens spent successfully",
        "amount_spent": amount,
        "new_balance": current_user.tokens_balance,
        "transaction_id": transaction.id
    }

@router.post("/earn")
async def earn_tokens(
    amount: float,
    description: str,
    related_entity_id: int = None,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Gagner des tokens (admin uniquement)"""
    if current_user.role != UserRole.ADMIN:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only admins can award tokens"
        )
    
    if amount <= 0:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Amount must be positive"
        )
    
    transaction = TokenService.earn_tokens(
        db, 
        current_user.id, 
        amount, 
        description, 
        related_entity_id
    )
    
    return {
        "message": "Tokens earned successfully",
        "amount_earned": amount,
        "new_balance": current_user.tokens_balance,
        "transaction_id": transaction.id
    }

@router.get("/stats")
async def get_token_stats(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Récupérer les statistiques de tokens de l'utilisateur"""
    transactions = TokenService.get_user_transactions(db, current_user.id, 0, 1000)
    
    # Calculer les statistiques
    total_earned = sum(t.amount for t in transactions if t.amount > 0 and t.transaction_type in ["earned", "reward"])
    total_spent = sum(abs(t.amount) for t in transactions if t.amount < 0 and t.transaction_type == "spent")
    net_balance = total_earned - total_spent
    
    # Compter par type de transaction
    earned_count = len([t for t in transactions if t.transaction_type == "earned"])
    spent_count = len([t for t in transactions if t.transaction_type == "spent"])
    reward_count = len([t for t in transactions if t.transaction_type == "reward"])
    
    return {
        "current_balance": current_user.tokens_balance,
        "total_earned": total_earned,
        "total_spent": total_spent,
        "net_balance": net_balance,
        "transaction_counts": {
            "earned": earned_count,
            "spent": spent_count,
            "rewards": reward_count
        },
        "total_transactions": len(transactions)
    }

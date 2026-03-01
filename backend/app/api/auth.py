import os
from uuid import uuid4

from fastapi import APIRouter, Depends, HTTPException, status, Form, UploadFile, File
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session
from ..database import get_db
from ..services.auth_service import AuthService
from ..schemas import UserCreate, UserLogin, UserResponse, Token, APIResponse
from ..config import settings
from ..models import User

router = APIRouter(prefix="/auth", tags=["authentication"])
security = HTTPBearer()

def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(security), db: Session = Depends(get_db)):
    """Dépendance pour obtenir l'utilisateur connecté"""
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Could not validate credentials",
        headers={"WWW-Authenticate": "Bearer"},
    )
    
    email = AuthService.verify_token(credentials.credentials)
    if email is None:
        raise credentials_exception
    
    user = AuthService.get_user_by_email(db, email=email)
    if user is None:
        raise credentials_exception
    
    return user

@router.post("/register", response_model=Token, status_code=status.HTTP_201_CREATED)
async def register(user: UserCreate, db: Session = Depends(get_db)):
    """Inscription d'un nouvel utilisateur"""
    # Vérifier si l'utilisateur existe déjà
    db_user = AuthService.get_user_by_email(db, email=user.email)
    if db_user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Email already registered"
        )
    
    # Créer l'utilisateur puis retourner un token aligné avec le frontend
    new_user = AuthService.create_user(db, user)
    access_token = AuthService.create_access_token(data={"sub": new_user.email})
    return Token(
        access_token=access_token,
        token_type="bearer",
        user=new_user
    )

@router.post("/login", response_model=Token)
async def login(user_credentials: UserLogin, db: Session = Depends(get_db)):
    """Connexion d'un utilisateur"""
    token = AuthService.login_user(db, user_credentials)
    if not token:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect email or password",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return token

@router.get("/me", response_model=UserResponse)
async def get_current_user_info(current_user: UserResponse = Depends(get_current_user)):
    """Récupérer les informations de l'utilisateur connecté"""
    return current_user

@router.put("/me", response_model=UserResponse)
async def update_current_user_info(
    full_name: str = Form(...),
    username: str = Form(...),
    phone: str | None = Form(None),
    avatar: UploadFile | None = File(None),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Mettre à jour les informations utilisateur + avatar optionnel."""
    full_name = full_name.strip()
    username = username.strip()

    if not full_name:
        raise HTTPException(status_code=status.HTTP_422_UNPROCESSABLE_ENTITY, detail="full_name is required")
    if not username:
        raise HTTPException(status_code=status.HTTP_422_UNPROCESSABLE_ENTITY, detail="username is required")

    existing_username = db.query(User).filter(User.username == username, User.id != current_user.id).first()
    if existing_username:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Username already in use")

    current_user.full_name = full_name
    current_user.username = username
    current_user.phone = phone.strip() if isinstance(phone, str) and phone.strip() else None

    if avatar and avatar.filename:
        content = await avatar.read()
        if content:
            avatar_dir = os.path.join(settings.UPLOAD_DIR, "avatars", str(current_user.id))
            os.makedirs(avatar_dir, exist_ok=True)
            extension = avatar.filename.rsplit(".", 1)[-1].lower() if "." in avatar.filename else "jpg"
            filename = f"{uuid4().hex[:16]}.{extension}"
            avatar_path = os.path.join(avatar_dir, filename)
            with open(avatar_path, "wb") as f:
                f.write(content)
            current_user.avatar_url = f"/{avatar_path.replace(os.sep, '/')}"

    db.add(current_user)
    db.commit()
    db.refresh(current_user)
    return current_user

@router.post("/refresh", response_model=Token)
async def refresh_token(current_user: UserResponse = Depends(get_current_user), db: Session = Depends(get_db)):
    """Rafraîchir le token JWT"""
    # Créer un nouveau token
    access_token = AuthService.create_access_token(data={"sub": current_user.email})
    
    return Token(
        access_token=access_token,
        token_type="bearer",
        user=current_user
    )

@router.post("/logout", response_model=APIResponse)
async def logout(current_user: UserResponse = Depends(get_current_user)):
    """Déconnexion (supprimer le token côté client)"""
    # Dans une vraie implémentation, on pourrait ajouter le token à une blacklist
    return APIResponse(
        success=True,
        message="Successfully logged out"
    )

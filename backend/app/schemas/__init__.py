from pydantic import BaseModel, EmailStr, Field, validator
from typing import Optional, List
from datetime import datetime
from ..models import UserRole, UserStatus, Category, VerificationStatus

# User Schemas
class UserBase(BaseModel):
    email: EmailStr
    username: str
    full_name: str
    phone: Optional[str] = None
    role: UserRole = UserRole.TOURIST

class UserCreate(UserBase):
    password: str = Field(..., min_length=8)
    
    @validator('password')
    def validate_password(cls, v):
        if len(v) < 8:
            raise ValueError('Password must be at least 8 characters long')
        return v

class UserUpdate(BaseModel):
    full_name: Optional[str] = None
    phone: Optional[str] = None
    avatar_url: Optional[str] = None

class UserResponse(UserBase):
    id: int
    status: UserStatus
    tokens_balance: float
    avatar_url: Optional[str] = None
    created_at: datetime
    
    class Config:
        from_attributes = True

class UserLogin(BaseModel):
    email: EmailStr
    password: str

class Token(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserResponse

# Destination Schemas
class DestinationBase(BaseModel):
    title: str = Field(..., min_length=1, max_length=200)
    description: str = Field(..., min_length=10)
    category: Category
    location_lat: float
    location_lng: float
    address: str
    region: str
    visit_duration: Optional[str] = None
    entry_fee: Optional[float] = None

class DestinationCreate(DestinationBase):
    pass

class DestinationUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    category: Optional[Category] = None
    location_lat: Optional[float] = None
    location_lng: Optional[float] = None
    address: Optional[str] = None
    region: Optional[str] = None
    visit_duration: Optional[str] = None
    entry_fee: Optional[float] = None
    image_url: Optional[str] = None

class DestinationResponse(DestinationBase):
    id: int
    image_url: Optional[str] = None
    rating: float
    is_featured: bool
    is_active: bool
    owner_id: Optional[int] = None
    created_at: datetime
    
    class Config:
        from_attributes = True

# Artisan Schemas
class ArtisanBase(BaseModel):
    specialty: str = Field(..., min_length=1)
    description: Optional[str] = None
    workshop_address: Optional[str] = None
    workshop_lat: Optional[float] = None
    workshop_lng: Optional[float] = None
    years_experience: Optional[int] = None
    certification_number: Optional[str] = None

class ArtisanCreate(ArtisanBase):
    pass

class ArtisanUpdate(BaseModel):
    specialty: Optional[str] = None
    description: Optional[str] = None
    workshop_address: Optional[str] = None
    workshop_lat: Optional[float] = None
    workshop_lng: Optional[float] = None
    years_experience: Optional[int] = None
    certification_number: Optional[str] = None

class ArtisanResponse(ArtisanBase):
    id: int
    user_id: int
    is_verified: bool
    rating: float
    created_at: datetime
    
    class Config:
        from_attributes = True

# Oeuvre Schemas
class OeuvreBase(BaseModel):
    title: str = Field(..., min_length=1, max_length=200)
    description: str = Field(..., min_length=10)
    category: Category
    materials: Optional[str] = None
    dimensions: Optional[str] = None
    weight: Optional[float] = None
    price: Optional[float] = None

class OeuvreCreate(OeuvreBase):
    pass

class OeuvreUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    category: Optional[Category] = None
    materials: Optional[str] = None
    dimensions: Optional[str] = None
    weight: Optional[float] = None
    price: Optional[float] = None
    image_url: Optional[str] = None
    is_for_sale: Optional[bool] = None

class OeuvreResponse(OeuvreBase):
    id: int
    image_url: Optional[str] = None
    qr_code_url: Optional[str] = None
    blockchain_hash: Optional[str] = None
    is_authentic: bool
    is_for_sale: bool
    artisan_id: int
    created_at: datetime
    
    class Config:
        from_attributes = True

# Review Schemas
class ReviewBase(BaseModel):
    rating: int = Field(..., ge=1, le=5)
    comment: Optional[str] = None

class ReviewCreate(ReviewBase):
    destination_id: int

class ReviewResponse(ReviewBase):
    id: int
    user_id: int
    destination_id: int
    created_at: datetime
    
    class Config:
        from_attributes = True

# Verification Schemas
class VerificationCreate(BaseModel):
    oeuvre_id: Optional[int] = None
    destination_id: Optional[int] = None
    scanned_image_url: Optional[str] = None

class VerificationResponse(BaseModel):
    id: int
    user_id: int
    oeuvre_id: Optional[int] = None
    destination_id: Optional[int] = None
    scanned_image_url: Optional[str] = None
    blockchain_verified: bool
    status: VerificationStatus
    verification_result: Optional[str] = None
    confidence_score: Optional[float] = None
    created_at: datetime
    
    class Config:
        from_attributes = True

# Token Transaction Schemas
class TokenTransactionResponse(BaseModel):
    id: int
    user_id: int
    amount: float
    transaction_type: str
    description: Optional[str] = None
    related_entity_id: Optional[int] = None
    created_at: datetime
    
    class Config:
        from_attributes = True

# API Response Schemas
class PaginatedResponse(BaseModel):
    items: List[dict]
    total: int
    page: int
    size: int
    pages: int

class APIResponse(BaseModel):
    success: bool
    message: str
    data: Optional[dict] = None


class UserInterestsUpdate(BaseModel):
    interests: List[str]


class UserEventCreate(BaseModel):
    entity_type: str
    entity_id: int
    event_type: str
    score: float = 1.0
    metadata: Optional[dict] = None

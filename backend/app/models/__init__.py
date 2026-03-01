from sqlalchemy import Column, Integer, String, Boolean, DateTime, Float, Text, ForeignKey, Enum, UniqueConstraint
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from ..database import Base
import enum

class UserRole(str, enum.Enum):
    TOURIST = "tourist"
    ARTISAN = "artisan"
    ADMIN = "admin"

class UserStatus(str, enum.Enum):
    ACTIVE = "active"
    INACTIVE = "inactive"
    PENDING = "pending"

class Category(str, enum.Enum):
    HISTORICAL = "historical"
    NATURAL = "natural"
    CULTURAL = "cultural"
    ARTISANAL = "artisanal"

class VerificationStatus(str, enum.Enum):
    PENDING = "pending"
    VERIFIED = "verified"
    REJECTED = "rejected"

class User(Base):
    __tablename__ = "users"
    
    id = Column(Integer, primary_key=True, index=True)
    email = Column(String, unique=True, index=True, nullable=False)
    username = Column(String, unique=True, index=True, nullable=False)
    password_hash = Column(String, nullable=False)
    full_name = Column(String, nullable=False)
    phone = Column(String, nullable=True)
    avatar_url = Column(String, nullable=True)
    role = Column(Enum(UserRole), default=UserRole.TOURIST, nullable=False)
    status = Column(Enum(UserStatus), default=UserStatus.ACTIVE, nullable=False)
    tokens_balance = Column(Float, default=0.0, nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    
    # Relations
    destinations = relationship("Destination", back_populates="owner")
    oeuvres = relationship("Oeuvre", back_populates="artisan")
    transactions = relationship("TokenTransaction", back_populates="user")
    verifications = relationship("Verification", back_populates="user")
    interests = relationship("UserInterest", back_populates="user")
    events = relationship("UserEvent", back_populates="user")
    favorite_destinations = relationship("DestinationFavorite", back_populates="user", cascade="all, delete-orphan")

class Destination(Base):
    __tablename__ = "destinations"
    
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String, nullable=False)
    description = Column(Text, nullable=False)
    category = Column(Enum(Category), nullable=False)
    location_lat = Column(Float, nullable=False)
    location_lng = Column(Float, nullable=False)
    address = Column(String, nullable=False)
    region = Column(String, nullable=False)
    country = Column(String, default="Côte d'Ivoire", nullable=False)
    image_url = Column(String, nullable=True)
    rating = Column(Float, default=0.0, nullable=False)
    visit_duration = Column(String, nullable=True)  # "2 hours", "half day", etc.
    entry_fee = Column(Float, nullable=True)
    is_featured = Column(Boolean, default=False, nullable=False)
    is_active = Column(Boolean, default=True, nullable=False)
    owner_id = Column(Integer, ForeignKey("users.id"), nullable=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    
    # Relations
    owner = relationship("User", back_populates="destinations")
    reviews = relationship("Review", back_populates="destination")
    verifications = relationship("Verification", back_populates="destination")
    favorites = relationship("DestinationFavorite", back_populates="destination", cascade="all, delete-orphan")


class DestinationFavorite(Base):
    __tablename__ = "destination_favorites"
    __table_args__ = (UniqueConstraint("user_id", "destination_id", name="uq_user_destination_favorite"),)

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    destination_id = Column(Integer, ForeignKey("destinations.id"), nullable=False, index=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now(), index=True)

    user = relationship("User", back_populates="favorite_destinations")
    destination = relationship("Destination", back_populates="favorites")

class Artisan(Base):
    __tablename__ = "artisans"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    specialty = Column(String, nullable=False)
    description = Column(Text, nullable=True)
    workshop_address = Column(String, nullable=True)
    workshop_lat = Column(Float, nullable=True)
    workshop_lng = Column(Float, nullable=True)
    years_experience = Column(Integer, nullable=True)
    certification_number = Column(String, nullable=True)
    is_verified = Column(Boolean, default=False, nullable=False)
    rating = Column(Float, default=0.0, nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    
    # Relations
    user = relationship("User")

class Oeuvre(Base):
    __tablename__ = "oeuvres"
    
    id = Column(Integer, primary_key=True, index=True)
    title = Column(String, nullable=False)
    description = Column(Text, nullable=False)
    category = Column(Enum(Category), nullable=False)
    materials = Column(String, nullable=True)
    dimensions = Column(String, nullable=True)
    weight = Column(Float, nullable=True)
    price = Column(Float, nullable=True)
    image_url = Column(String, nullable=True)
    qr_code_url = Column(String, nullable=True)
    blockchain_hash = Column(String, nullable=True, unique=True)
    is_authentic = Column(Boolean, default=True, nullable=False)
    is_for_sale = Column(Boolean, default=True, nullable=False)
    artisan_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    
    # Relations
    artisan = relationship("User", back_populates="oeuvres")
    verifications = relationship("Verification", back_populates="oeuvre")
    reference_images = relationship("OeuvreReferenceImage", back_populates="oeuvre")


class OeuvreReferenceImage(Base):
    __tablename__ = "oeuvre_reference_images"

    id = Column(Integer, primary_key=True, index=True)
    oeuvre_id = Column(Integer, ForeignKey("oeuvres.id"), nullable=False, index=True)
    image_url = Column(String, nullable=False)
    angle_label = Column(String, nullable=True)
    fingerprint = Column(String, nullable=False, index=True)
    embedding_json = Column(Text, nullable=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())

    oeuvre = relationship("Oeuvre", back_populates="reference_images")

class Review(Base):
    __tablename__ = "reviews"
    
    id = Column(Integer, primary_key=True, index=True)
    rating = Column(Integer, nullable=False)  # 1-5
    comment = Column(Text, nullable=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    destination_id = Column(Integer, ForeignKey("destinations.id"), nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # Relations
    user = relationship("User")
    destination = relationship("Destination", back_populates="reviews")

class Verification(Base):
    __tablename__ = "verifications"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    oeuvre_id = Column(Integer, ForeignKey("oeuvres.id"), nullable=True)
    destination_id = Column(Integer, ForeignKey("destinations.id"), nullable=True)
    scanned_image_url = Column(String, nullable=True)
    blockchain_verified = Column(Boolean, default=False, nullable=False)
    status = Column(Enum(VerificationStatus), default=VerificationStatus.PENDING, nullable=False)
    verification_result = Column(Text, nullable=True)
    confidence_score = Column(Float, nullable=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # Relations
    user = relationship("User", back_populates="verifications")
    oeuvre = relationship("Oeuvre", back_populates="verifications")
    destination = relationship("Destination", back_populates="verifications")

class TokenTransaction(Base):
    __tablename__ = "token_transactions"
    
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    amount = Column(Float, nullable=False)
    transaction_type = Column(String, nullable=False)  # "earned", "spent", "reward"
    description = Column(String, nullable=True)
    related_entity_id = Column(Integer, nullable=True)  # destination_id, oeuvre_id, etc.
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    
    # Relations
    user = relationship("User", back_populates="transactions")


class UserInterest(Base):
    __tablename__ = "user_interests"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False)
    interest_tag = Column(String, nullable=False, index=True)
    weight = Column(Float, default=1.0, nullable=False)
    created_at = Column(DateTime(timezone=True), server_default=func.now())

    user = relationship("User", back_populates="interests")


class UserEvent(Base):
    __tablename__ = "user_events"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=True)
    entity_type = Column(String, nullable=False)  # destination, oeuvre, artisan
    entity_id = Column(Integer, nullable=False, index=True)
    event_type = Column(String, nullable=False, index=True)  # view, click, favorite, visit, audio_play
    score = Column(Float, default=1.0, nullable=False)
    metadata_json = Column(Text, nullable=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now(), index=True)

    user = relationship("User", back_populates="events")

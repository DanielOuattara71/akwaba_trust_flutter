from fastapi import FastAPI, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from fastapi.responses import JSONResponse
from contextlib import asynccontextmanager
import os
from sqlalchemy.orm import Session

from .database import engine, Base, SessionLocal
from .api import auth, destinations, oeuvres, tokens, discovery, ai, admin
from .config import settings
from .services.seed_service import SeedService

# Créer les tables de la base de données
@asynccontextmanager
async def lifespan(app: FastAPI):
    # Démarrage
    print("🚀 Starting Akwaba Trust Backend API...")
    
    # Créer les tables
    Base.metadata.create_all(bind=engine)
    db: Session = SessionLocal()
    try:
        SeedService.seed_initial_data(db)
    finally:
        db.close()
    
    # Créer le dossier d'upload s'il n'existe pas
    os.makedirs(settings.UPLOAD_DIR, exist_ok=True)
    os.makedirs(f"{settings.UPLOAD_DIR}/destinations", exist_ok=True)
    os.makedirs(f"{settings.UPLOAD_DIR}/oeuvres", exist_ok=True)
    os.makedirs(f"{settings.UPLOAD_DIR}/scans", exist_ok=True)
    
    print("✅ Database tables created")
    print("✅ Upload directories created")
    print("🌐 API is ready!")
    
    yield
    
    # Arrêt
    print("🛑 Shutting down Akwaba Trust Backend API...")

# Créer l'application FastAPI
app = FastAPI(
    title="Akwaba Trust API",
    description="Backend API for African Heritage Travel App",
    version="1.0.0",
    lifespan=lifespan
)

# Configuration CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.ALLOWED_ORIGINS,
    allow_origin_regex=settings.ALLOWED_ORIGIN_REGEX,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Servir les fichiers statiques (uploads)
os.makedirs(settings.UPLOAD_DIR, exist_ok=True)
app.mount("/uploads", StaticFiles(directory=settings.UPLOAD_DIR), name="uploads")

# Inclure les routes API
app.include_router(auth.router, prefix="/api/v1")
app.include_router(destinations.router, prefix="/api/v1")
app.include_router(oeuvres.router, prefix="/api/v1")
app.include_router(tokens.router, prefix="/api/v1")
app.include_router(discovery.router, prefix="/api/v1")
app.include_router(ai.router, prefix="/api/v1")
app.include_router(admin.router, prefix="/api/v1")

# Route racine
@app.get("/")
async def root():
    """Route racine pour vérifier que l'API fonctionne"""
    return {
        "message": "🌍 Welcome to Akwaba Trust API",
        "version": "1.0.0",
        "status": "active",
        "docs": "/docs",
        "redoc": "/redoc"
    }

# Route de santé
@app.get("/health")
async def health_check():
    """Vérifier l'état de santé de l'API"""
    return {
        "status": "healthy",
        "database": "connected",
        "api": "running"
    }

# Gestion des erreurs globales
@app.exception_handler(HTTPException)
async def http_exception_handler(request, exc):
    return JSONResponse(
        status_code=exc.status_code,
        content={
            "error": {
                "status_code": exc.status_code,
                "detail": exc.detail,
                "type": "http_error"
            }
        },
    )

@app.exception_handler(Exception)
async def general_exception_handler(request, exc):
    return JSONResponse(
        status_code=500,
        content={
            "error": {
                "status_code": 500,
                "detail": "Internal server error",
                "type": "server_error"
            }
        },
    )

# Informations sur l'API
@app.get("/api/info")
async def api_info():
    """Informations sur l'API"""
    return {
        "name": "Akwaba Trust API",
        "description": "Backend API for African Heritage Travel App",
        "version": "1.0.0",
        "features": [
            "User authentication with JWT",
            "Destination management",
            "Artisan oeuvre management",
            "Blockchain verification simulation",
            "Token economy system",
            "File upload support",
            "Geographic search",
            "Reviews and ratings"
        ],
        "endpoints": {
            "authentication": "/api/v1/auth",
            "destinations": "/api/v1/destinations",
            "oeuvres": "/api/v1/oeuvres",
            "tokens": "/api/v1/tokens",
            "discovery": "/api/v1/live-pulse, /api/v1/artisans/map",
            "ai": "/api/v1/ai/recommendations, /api/v1/ai/trending-hidden-gems",
            "admin": "/api/v1/admin/overview, /api/v1/admin/oeuvres"
        },
        "documentation": {
            "swagger": "/docs",
            "redoc": "/redoc"
        }
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "app.main:app",
        host="0.0.0.0",
        port=8000,
        reload=True,
        log_level="info"
    )

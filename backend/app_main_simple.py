from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel

app = FastAPI(title="Akwaba Trust API - Test Mode")

# Configuration CORS pour le frontend
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000", "http://localhost:8080", "http://localhost:3000"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

class HealthCheck(BaseModel):
    status: str
    message: str
    backend_url: str

class Destination(BaseModel):
    id: int
    title: str
    description: str
    category: str
    location_lat: float
    location_lng: float
    address: str
    region: str
    rating: float

# Données de test
destinations = [
    {
        "id": 1,
        "title": "Basilique Saint-Paul",
        "description": "Plus ancienne église de Côte d'Ivoire, chef-lieu de la région des Lagunes",
        "category": "historical",
        "location_lat": 5.6607,
        "location_lng": -4.0265,
        "address": "Basilique Saint-Paul, Côte d'Ivoire",
        "region": "Bas-Sassandra",
        "rating": 4.8
    },
    {
        "id": 2,
        "title": "Parc National de Taï",
        "description": "Le plus grand parc national d'Afrique de l'Ouest avec sa faune sauvage unique",
        "category": "natural",
        "location_lat": 6.2537,
        "location_lng": -4.7650,
        "address": "Parc National de Taï, Côte d'Ivoire",
        "region": "Haut-Sassandra",
        "rating": 4.9
    },
    {
        "id": 3,
        "title": "Marché de Grand-Bassam",
        "description": "Marché traditionnel avec artisans locaux et produits artisanaux",
        "category": "cultural",
        "location_lat": 5.2770,
        "location_lng": -3.9389,
        "address": "Grand-Bassam, Côte d'Ivoire",
        "region": "Abidjan",
        "rating": 4.5
    }
]

@app.get("/")
async def root():
    return {
        "message": "🌍 Bienvenue dans l'API Akwaba Trust",
        "version": "1.0.0",
        "status": "active",
        "docs": "/docs",
        "frontend": "http://localhost:3000"
    }

@app.get("/api/v1/health")
async def health_check():
    return HealthCheck(
        status="healthy",
        message="Backend API is running successfully!",
        backend_url="http://localhost:8000"
    )

@app.get("/api/v1/destinations", response_model=list[Destination])
async def get_destinations():
    return destinations

@app.get("/api/v1/live-pulse")
async def get_live_pulse():
    return {
        "activeExplorers": 1240,
        "recentUserAvatars": [
            "https://i.pravatar.cc/40?img=1",
            "https://i.pravatar.cc/40?img=2",
            "https://i.pravatar.cc/40?img=3",
            "https://i.pravatar.cc/40?img=4",
            "https://i.pravatar.cc/40?img=5",
        ],
    }

@app.get("/api/v1/destinations/{destination_id}", response_model=Destination)
async def get_destination(destination_id: int):
    for destination in destinations:
        if destination["id"] == destination_id:
            return destination
    return {"error": "Destination not found"}

if __name__ == "__main__":
    import uvicorn
    print("🚀 Démarrage de l'API Akwaba Trust...")
    print("📚 Documentation: http://localhost:8000/docs")
    print("🌐 Frontend: http://localhost:3000")
    print("🔍 ReDoc: http://localhost:8000/redoc")
    uvicorn.run(app, host="0.0.0.0", port=8000, reload=True)

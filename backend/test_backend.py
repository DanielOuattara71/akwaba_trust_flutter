from fastapi import FastAPI
from pydantic import BaseModel

app = FastAPI(title="Akwaba Trust API Test")

class HealthCheck(BaseModel):
    status: str
    message: str
    backend_url: str

@app.get("/api/v1/health")
async def health_check():
    return HealthCheck(
        status="healthy",
        message="Backend API is running!",
        backend_url="http://localhost:8000"
    )

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000, reload=True)

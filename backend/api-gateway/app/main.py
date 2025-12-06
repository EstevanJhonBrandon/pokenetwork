from fastapi import FastAPI, Depends, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.middleware.trustedhost import TrustedHostMiddleware
from contextlib import asynccontextmanager
import httpx
from app.routes import auth, social, trading, geo, admin
from app.middleware.auth_middleware import AuthMiddleware
from app.dependencies import get_current_user
from app.database import init_db
import os

@asynccontextmanager
async def lifespan(app: FastAPI):
    # Startup
    await init_db()
    print("PokéNetwork API Gateway started ")
    yield
    # Shutdown
    print("PokéNetwork API Gateway stopped ")

app = FastAPI(
    title="PokéNetwork API Gateway",
    description="Gateway principal para los servicios de PokéNetwork",
    version="1.0.0",
    lifespan=lifespan
)

# Middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=os.getenv("ALLOWED_ORIGINS", "http://localhost:3000").split(","),
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.add_middleware(TrustedHostMiddleware, allowed_hosts=["*"])
app.add_middleware(AuthMiddleware)

# Service URLs
SERVICE_URLS = {
    "social": os.getenv("SOCIAL_SERVICE_URL", "http://social-service:8001"),
    "trading": os.getenv("TRADING_SERVICE_URL", "http://trading-service:8002"),
    "geo": os.getenv("GEO_SERVICE_URL", "http://geo-service:8003"),
}

# Routers
app.include_router(auth.router, prefix="/auth", tags=["authentication"])
app.include_router(social.router, prefix="/social", tags=["social"])
app.include_router(trading.router, prefix="/trading", tags=["trading"])
app.include_router(geo.router, prefix="/geo", tags=["geo"])
app.include_router(admin.router, prefix="/admin", tags=["admin"])

@app.get("/")
async def root():
    return {
        "message": "PokéNetwork API Gateway",
        "version": "1.0.0",
        "services": list(SERVICE_URLS.keys())
    }

@app.get("/health")
async def health_check():
    """Health check para todos los servicios"""
    services_status = {}
    
    async with httpx.AsyncClient() as client:
        for service_name, service_url in SERVICE_URLS.items():
            try:
                response = await client.get(f"{service_url}/health", timeout=5.0)
                services_status[service_name] = {
                    "status": "healthy" if response.status_code == 200 else "unhealthy",
                    "response_time": response.elapsed.total_seconds()
                }
            except Exception as e:
                services_status[service_name] = {
                    "status": "unreachable",
                    "error": str(e)
                }
    
    return {
        "gateway": "healthy",
        "services": services_status
    }

@app.get("/protected")
async def protected_route(current_user: dict = Depends(get_current_user)):
    return {
        "message": "This is a protected route",
        "user": current_user
    }

@app.post("/social/friends")
async def add_friend(current_user=Depends(get_current_user)):
    data = await request.json()
    data["user_id"] = current_user["sub"]

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
from fastapi import APIRouter, Depends, HTTPException
import httpx
import os
from app.dependencies.auth_dependencies import get_current_user

router = APIRouter()

@router.get("/stats")
async def get_admin_stats(current_user: dict = Depends(get_current_user)):
    # Verificar si el usuario es admin (en una implementación real)
    if not current_user.get("is_admin", False):
        raise HTTPException(status_code=403, detail="Admin access required")
    
    # Recopilar stats de todos los servicios
    stats = {}
    services = {
        "social": os.getenv("SOCIAL_SERVICE_URL", "http://social-service:8001"),
        "trading": os.getenv("TRADING_SERVICE_URL", "http://trading-service:8002"),
        "geo": os.getenv("GEO_SERVICE_URL", "http://geo-service:8003"),
    }
    
    async with httpx.AsyncClient(timeout=5.0) as client:
        for service_name, service_url in services.items():
            try:
                response = await client.get(f"{service_url}/admin/stats")
                stats[service_name] = response.json()
            except httpx.RequestError:
                stats[service_name] = {"error": "Service unavailable"}
    
    return stats

@router.get("/monitoring")
async def get_system_metrics(current_user: dict = Depends(get_current_user)):
    if not current_user.get("is_admin", False):
        raise HTTPException(status_code=403, detail="Admin access required")
    
    # En una implementación real, esto conectaría con un sistema de monitoreo
    return {
        "system_metrics": {
            "cpu_usage": 45.2,
            "memory_usage": 67.8,
            "active_connections": 1247,
            "response_time_avg": 125.3
        }
    }
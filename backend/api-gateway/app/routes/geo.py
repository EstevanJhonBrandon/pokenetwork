from fastapi import APIRouter, Depends, HTTPException, Query
from typing import List, Optional
from pydantic import BaseModel
import httpx
import os
from app.dependencies.auth_dependencies import get_current_user, get_optional_user

router = APIRouter()

GEO_SERVICE_URL = os.getenv("GEO_SERVICE_URL", "http://geo-service:8003")

class SightingData(BaseModel):
    pokemon_id: int
    lat: float
    lng: float
    rarity: str = "common"

@router.get("/nearby")
async def get_nearby(
    lat: float = Query(..., description="Latitude"),
    lng: float = Query(..., description="Longitude"),
    radius: float = Query(5.0, description="Radius in kilometers"),
    current_user: Optional[dict] = Depends(get_optional_user)
):
    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            response = await client.get(
                f"{GEO_SERVICE_URL}/nearby",
                params={"lat": lat, "lng": lng, "radius": radius}
            )
            return response.json()
        except httpx.RequestError:
            raise HTTPException(
                status_code=503,
                detail="Geo service unavailable"
            )

@router.post("/sightings")
async def report_sighting(
    sighting_data: SightingData,
    current_user: dict = Depends(get_current_user)
):
    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            response = await client.post(
                f"{GEO_SERVICE_URL}/sightings",
                json={
                    "user_id": current_user["user_id"],
                    "pokemon_id": sighting_data.pokemon_id,
                    "lat": sighting_data.lat,
                    "lng": sighting_data.lng,
                    "rarity": sighting_data.rarity
                }
            )
            return response.json()
        except httpx.RequestError:
            raise HTTPException(
                status_code=503,
                detail="Geo service unavailable"
            )

@router.get("/events")
async def get_events(
    lat: Optional[float] = Query(None),
    lng: Optional[float] = Query(None),
    radius: Optional[float] = Query(None)
):
    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            params = {}
            if lat and lng:
                params.update({"lat": lat, "lng": lng})
            if radius:
                params["radius"] = radius
                
            response = await client.get(f"{GEO_SERVICE_URL}/events", params=params)
            return response.json()
        except httpx.RequestError:
            raise HTTPException(
                status_code=503,
                detail="Geo service unavailable"
            )

@router.get("/heatmap")
async def get_heatmap(
    pokemon_id: Optional[int] = Query(None),
    days: int = Query(7, ge=1, le=30)
):
    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            params = {"days": days}
            if pokemon_id:
                params["pokemon_id"] = pokemon_id
                
            response = await client.get(f"{GEO_SERVICE_URL}/heatmap", params=params)
            return response.json()
        except httpx.RequestError:
            raise HTTPException(
                status_code=503,
                detail="Geo service unavailable"
            )
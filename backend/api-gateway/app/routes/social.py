from fastapi import APIRouter, Depends, HTTPException, Query
from typing import List, Optional
import httpx
import os
from app.dependencies.auth_dependencies import get_current_user, get_optional_user

router = APIRouter()

SOCIAL_SERVICE_URL = os.getenv("SOCIAL_SERVICE_URL", "http://social-service:8001")

@router.get("/feed")
async def get_social_feed(
    page: int = Query(1, ge=1),
    limit: int = Query(20, ge=1, le=100),
    current_user: Optional[dict] = Depends(get_optional_user)
):
    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            params = {"page": page, "limit": limit}
            if current_user:
                params["user_id"] = current_user["user_id"]
                
            response = await client.get(
                f"{SOCIAL_SERVICE_URL}/feed",
                params=params
            )
            return response.json()
        except httpx.RequestError:
            raise HTTPException(
                status_code=503,
                detail="Social service unavailable"
            )

@router.post("/posts")
async def create_post(
    content: str,
    location: Optional[str] = None,
    current_user: dict = Depends(get_current_user)
):
    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            response = await client.post(
                f"{SOCIAL_SERVICE_URL}/posts",
                json={
                    "user_id": current_user["user_id"],
                    "content": content,
                    "location": location
                }
            )
            return response.json()
        except httpx.RequestError:
            raise HTTPException(
                status_code=503,
                detail="Social service unavailable"
            )

@router.get("/friends")
async def get_friends(current_user: dict = Depends(get_current_user)):
    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            response = await client.get(
                f"{SOCIAL_SERVICE_URL}/users/{current_user['user_id']}/friends"
            )
            return response.json()
        except httpx.RequestError:
            raise HTTPException(
                status_code=503,
                detail="Social service unavailable"
            )

@router.post("/friends/{friend_id}")
async def add_friend(friend_id: str, current_user: dict = Depends(get_current_user)):
    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            response = await client.post(
                f"{SOCIAL_SERVICE_URL}/users/{current_user['user_id']}/friends",
                json={"friend_id": friend_id}
            )
            return response.json()
        except httpx.RequestError:
            raise HTTPException(
                status_code=503,
                detail="Social service unavailable"
            )

@router.get("/users/{username}/profile")
async def get_user_profile(username: str):
    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            response = await client.get(f"{SOCIAL_SERVICE_URL}/users/{username}/profile")
            return response.json()
        except httpx.RequestError:
            raise HTTPException(
                status_code=503,
                detail="Social service unavailable"
            )
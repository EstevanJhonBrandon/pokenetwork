from fastapi import APIRouter, Depends, HTTPException, Query
from typing import List, Optional
from pydantic import BaseModel
import httpx
import os
from app.dependencies.auth_dependencies import get_current_user

router = APIRouter()

TRADING_SERVICE_URL = os.getenv("TRADING_SERVICE_URL", "http://trading-service:8002")

class TradeOffer(BaseModel):
    pokemon_offer_id: int
    pokemon_receive_id: int
    target_user_id: str

@router.get("/marketplace")
async def get_marketplace(
    type_filter: Optional[str] = Query(None),
    min_level: Optional[int] = Query(None),
    max_level: Optional[int] = Query(None),
    page: int = Query(1, ge=1),
    limit: int = Query(20, ge=1, le=100)
):
    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            params = {
                "page": page,
                "limit": limit,
                "type": type_filter,
                "min_level": min_level,
                "max_level": max_level
            }
            # Remove None values
            params = {k: v for k, v in params.items() if v is not None}
            
            response = await client.get(
                f"{TRADING_SERVICE_URL}/marketplace",
                params=params
            )
            return response.json()
        except httpx.RequestError:
            raise HTTPException(
                status_code=503,
                detail="Trading service unavailable"
            )

@router.get("/my-trades")
async def get_my_trades(current_user: dict = Depends(get_current_user)):
    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            response = await client.get(
                f"{TRADING_SERVICE_URL}/users/{current_user['user_id']}/trades"
            )
            return response.json()
        except httpx.RequestError:
            raise HTTPException(
                status_code=503,
                detail="Trading service unavailable"
            )

@router.post("/trades")
async def create_trade(
    trade_data: TradeOffer,
    current_user: dict = Depends(get_current_user)
):
    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            response = await client.post(
                f"{TRADING_SERVICE_URL}/trades",
                json={
                    "user_offer_id": current_user["user_id"],
                    "user_receive_id": trade_data.target_user_id,
                    "pokemon_offer_id": trade_data.pokemon_offer_id,
                    "pokemon_receive_id": trade_data.pokemon_receive_id
                }
            )
            return response.json()
        except httpx.RequestError:
            raise HTTPException(
                status_code=503,
                detail="Trading service unavailable"
            )

@router.post("/trades/{trade_id}/accept")
async def accept_trade(trade_id: str, current_user: dict = Depends(get_current_user)):
    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            response = await client.post(
                f"{TRADING_SERVICE_URL}/trades/{trade_id}/accept",
                json={"user_id": current_user["user_id"]}
            )
            return response.json()
        except httpx.RequestError:
            raise HTTPException(
                status_code=503,
                detail="Trading service unavailable"
            )

@router.post("/trades/{trade_id}/reject")
async def reject_trade(trade_id: str, current_user: dict = Depends(get_current_user)):
    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            response = await client.post(
                f"{TRADING_SERVICE_URL}/trades/{trade_id}/reject",
                json={"user_id": current_user["user_id"]}
            )
            return response.json()
        except httpx.RequestError:
            raise HTTPException(
                status_code=503,
                detail="Trading service unavailable"
            )

@router.get("/offers")
async def get_trade_offers(current_user: dict = Depends(get_current_user)):
    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            response = await client.get(
                f"{TRADING_SERVICE_URL}/users/{current_user['user_id']}/offers"
            )
            return response.json()
        except httpx.RequestError:
            raise HTTPException(
                status_code=503,
                detail="Trading service unavailable"
            )
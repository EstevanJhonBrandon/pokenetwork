from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from typing import List, Optional

from app.database import get_db
from app.models.trade import Trade, TradeStatus

router = APIRouter()

@router.get("/")
async def get_marketplace(
    type_filter: Optional[str] = Query(None),
    min_level: Optional[int] = Query(None, ge=1, le=100),
    max_level: Optional[int] = Query(None, ge=1, le=100),
    page: int = Query(1, ge=1),
    limit: int = Query(20, ge=1, le=100),
    db: AsyncSession = Depends(get_db)
):
    skip = (page - 1) * limit
    
    # Base query for active trades
    query = select(Trade).where(Trade.status == TradeStatus.PENDING)
    
    # Apply filters (en una implementación real, estos filtrarían por datos de Pokémon)
    # Por ahora solo devolvemos trades pendientes
    
    query = query.offset(skip).limit(limit).order_by(Trade.created_at.desc())
    
    result = await db.execute(query)
    trades = result.scalars().all()
    
    # Simular datos de Pokémon para la demostración
    enhanced_trades = []
    for trade in trades:
        trade_data = trade.to_dict()
        # Añadir datos simulados de Pokémon
        trade_data["pokemon_offer"] = {
            "id": trade.pokemon_offer_id,
            "name": "pikachu",  # En realidad vendría de una base de datos de Pokémon
            "level": 25,
            "types": ["electric"]
        }
        trade_data["pokemon_receive"] = {
            "id": trade.pokemon_receive_id,
            "name": "charmander",
            "level": 20,
            "types": ["fire"]
        }
        enhanced_trades.append(trade_data)
    
    return {
        "trades": enhanced_trades,
        "pagination": {
            "page": page,
            "limit": limit,
            "total": len(enhanced_trades)
        }
    }
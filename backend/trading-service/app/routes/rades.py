from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from typing import List, Optional
import uuid

from app.database import get_db
from app.models.trade import Trade, TradeStatus

router = APIRouter()

@router.get("/")
async def get_trades(
    user_id: Optional[str] = Query(None),
    status: Optional[TradeStatus] = Query(None),
    page: int = Query(1, ge=1),
    limit: int = Query(20, ge=1, le=100),
    db: AsyncSession = Depends(get_db)
):
    skip = (page - 1) * limit
    
    query = select(Trade)
    
    if user_id:
        query = query.where(
            (Trade.user_offer_id == user_id) | (Trade.user_receive_id == user_id)
        )
    
    if status:
        query = query.where(Trade.status == status)
    
    query = query.offset(skip).limit(limit).order_by(Trade.created_at.desc())
    
    result = await db.execute(query)
    trades = result.scalars().all()
    
    return {
        "trades": [trade.to_dict() for trade in trades],
        "pagination": {
            "page": page,
            "limit": limit,
            "total": len(trades)
        }
    }

@router.post("/")
async def create_trade(
    user_offer_id: str,
    user_receive_id: str,
    pokemon_offer_id: int,
    pokemon_receive_id: int,
    notes: Optional[str] = None,
    db: AsyncSession = Depends(get_db)
):
    if user_offer_id == user_receive_id:
        raise HTTPException(status_code=400, detail="Cannot trade with yourself")
    
    trade = Trade(
        id=str(uuid.uuid4()),
        user_offer_id=user_offer_id,
        user_receive_id=user_receive_id,
        pokemon_offer_id=pokemon_offer_id,
        pokemon_receive_id=pokemon_receive_id,
        notes=notes
    )
    
    db.add(trade)
    await db.commit()
    await db.refresh(trade)
    
    return trade.to_dict()

@router.post("/{trade_id}/accept")
async def accept_trade(trade_id: str, user_id: str, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Trade).where(Trade.id == trade_id))
    trade = result.scalar_one_or_none()
    
    if not trade:
        raise HTTPException(status_code=404, detail="Trade not found")
    
    if trade.user_receive_id != user_id:
        raise HTTPException(status_code=403, detail="Not authorized to accept this trade")
    
    if trade.status != TradeStatus.PENDING:
        raise HTTPException(status_code=400, detail="Trade is not in pending status")
    
    trade.status = TradeStatus.ACCEPTED
    await db.commit()
    
    return trade.to_dict()

@router.post("/{trade_id}/reject")
async def reject_trade(trade_id: str, user_id: str, db: AsyncSession = Depends(get_db)):
    result = await db.execute(select(Trade).where(Trade.id == trade_id))
    trade = result.scalar_one_or_none()
    
    if not trade:
        raise HTTPException(status_code=404, detail="Trade not found")
    
    if trade.user_receive_id != user_id:
        raise HTTPException(status_code=403, detail="Not authorized to reject this trade")
    
    if trade.status != TradeStatus.PENDING:
        raise HTTPException(status_code=400, detail="Trade is not in pending status")
    
    trade.status = TradeStatus.REJECTED
    await db.commit()
    
    return trade.to_dict()

@router.get("/users/{user_id}/trades")
async def get_user_trades(user_id: str, db: AsyncSession = Depends(get_db)):
    result = await db.execute(
        select(Trade).where(
            (Trade.user_offer_id == user_id) | (Trade.user_receive_id == user_id)
        ).order_by(Trade.created_at.desc())
    )
    trades = result.scalars().all()
    
    return {"trades": [trade.to_dict() for trade in trades]}
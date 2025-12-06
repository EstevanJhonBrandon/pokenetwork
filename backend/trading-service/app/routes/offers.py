from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
import uuid
import json

from app.database import get_db
from app.models.offer import TradeOffer

router = APIRouter()

@router.get("/")
async def get_offers(db: AsyncSession = Depends(get_db)):
    result = await db.execute(
        select(TradeOffer).where(TradeOffer.is_active == True).order_by(TradeOffer.created_at.desc())
    )
    offers = result.scalars().all()
    
    return {"offers": [offer.to_dict() for offer in offers]}

@router.post("/")
async def create_offer(
    db: AsyncSession = Depends(get_db),
    user = Depends(get_current_user),
    pokemon_offer_id: int,
    pokemon_wanted_ids: list,
    description: str = "",
    db: AsyncSession = Depends(get_db)
):
    offer = TradeOffer(
        id=str(uuid.uuid4()),
        user_id = user.sub,
        pokemon_offer_id=pokemon_offer_id,
        pokemon_wanted_ids=json.dumps(pokemon_wanted_ids),
        description=description
    )
    
    db.add(offer)
    await db.commit()
    await db.refresh(offer)
    
    return offer.to_dict()

@router.get("/users/{user_id}/offers")
async def get_user_offers(user_id: str, db: AsyncSession = Depends(get_db)):
    result = await db.execute(
        select(TradeOffer).where(TradeOffer.user_id == user_id).order_by(TradeOffer.created_at.desc())
    )
    offers = result.scalars().all()
    
    return {"offers": [offer.to_dict() for offer in offers]}
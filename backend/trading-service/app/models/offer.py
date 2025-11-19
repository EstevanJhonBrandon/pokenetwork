from sqlalchemy import Column, String, Integer, DateTime, Text, Boolean
from sqlalchemy.sql import func
from app.database import Base

class TradeOffer(Base):
    __tablename__ = "trade_offers"
    
    id = Column(String, primary_key=True, index=True)
    user_id = Column(String, nullable=False, index=True)
    pokemon_offer_id = Column(Integer, nullable=False)
    pokemon_wanted_ids = Column(Text, nullable=False)  # JSON array of Pokémon IDs
    description = Column(Text, nullable=True)
    is_active = Column(Boolean, default=True)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    
    # Pokémon details
    pokemon_offer_data = Column(Text, nullable=True)  # JSON string with Pokémon details
    
    def to_dict(self):
        return {
            "id": self.id,
            "user_id": self.user_id,
            "pokemon_offer_id": self.pokemon_offer_id,
            "pokemon_wanted_ids": self.pokemon_wanted_ids,
            "description": self.description,
            "is_active": self.is_active,
            "created_at": self.created_at.isoformat() if self.created_at else None,
            "updated_at": self.updated_at.isoformat() if self.updated_at else None
        }
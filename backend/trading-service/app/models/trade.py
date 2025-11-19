from sqlalchemy import Column, String, Integer, DateTime, Text, ForeignKey, Enum as SQLEnum
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship
from app.database import Base
import enum

class TradeStatus(enum.Enum):
    PENDING = "pending"
    ACCEPTED = "accepted"
    REJECTED = "rejected"
    COMPLETED = "completed"
    CANCELLED = "cancelled"

class Trade(Base):
    __tablename__ = "trades"
    
    id = Column(String, primary_key=True, index=True)
    user_offer_id = Column(String, nullable=False, index=True)
    user_receive_id = Column(String, nullable=False, index=True)
    pokemon_offer_id = Column(Integer, nullable=False)
    pokemon_receive_id = Column(Integer, nullable=False)
    status = Column(SQLEnum(TradeStatus), default=TradeStatus.PENDING)
    created_at = Column(DateTime(timezone=True), server_default=func.now())
    updated_at = Column(DateTime(timezone=True), onupdate=func.now())
    completed_at = Column(DateTime(timezone=True), nullable=True)
    
    # Additional trade details
    pokemon_offer_data = Column(Text, nullable=True)  # JSON string with Pokémon details
    pokemon_receive_data = Column(Text, nullable=True)
    notes = Column(Text, nullable=True)
    
    def to_dict(self):
        return {
            "id": self.id,
            "user_offer_id": self.user_offer_id,
            "user_receive_id": self.user_receive_id,
            "pokemon_offer_id": self.pokemon_offer_id,
            "pokemon_receive_id": self.pokemon_receive_id,
            "status": self.status.value,
            "created_at": self.created_at.isoformat() if self.created_at else None,
            "updated_at": self.updated_at.isoformat() if self.updated_at else None,
            "completed_at": self.completed_at.isoformat() if self.completed_at else None,
            "notes": self.notes
        }
from pydantic import BaseModel, EmailStr
from typing import Optional
from datetime import datetime

class UserBase(BaseModel):
    username: str
    email: EmailStr
    avatar_url: Optional[str] = None

class UserCreate(UserBase):
    password: str

class UserResponse(UserBase):
    user_id: str
    level: int = 1
    reputation: int = 0
    pokemon_count: int = 0
    trades_completed: int = 0
    friends_count: int = 0
    team: Optional[str] = None
    region: str = "Kanto"
    created_at: datetime
    
    class Config:
        from_attributes = True

class UserUpdate(BaseModel):
    bio: Optional[str] = None
    avatar_url: Optional[str] = None
    team: Optional[str] = None
    region: Optional[str] = None
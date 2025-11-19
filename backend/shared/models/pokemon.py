from pydantic import BaseModel
from typing import List, Optional

class PokemonBase(BaseModel):
    id: int
    name: str
    types: List[str]
    height: Optional[float] = None
    weight: Optional[float] = None

class PokemonDetail(PokemonBase):
    abilities: List[str] = []
    stats: dict = {}
    moves: List[str] = []
    sprite_url: str

class UserPokemon(BaseModel):
    pokemon_id: int
    user_id: str
    level: int = 1
    iv: float = 0.0  # Individual Values
    moves: List[str] = []
    caught_at: str
from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from pydantic import BaseModel
import httpx
import os
from app.dependencies.auth_dependencies import get_current_user

router = APIRouter()

class UserRegister(BaseModel):
    username: str
    email: str
    password: str

class Token(BaseModel):
    access_token: str
    token_type: str
    user: dict

@router.post("/register", response_model=Token)
async def register(user_data: UserRegister):
    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            # En una implementación real, esto iría al servicio de autenticación
            # Por ahora simulamos la creación de usuario
            response = await client.post(
                f"{os.getenv('AUTH_SERVICE_URL', 'http://localhost:8004')}/register",
                json=user_data.dict()
            )
            
            if response.status_code == 200:
                return response.json()
            else:
                raise HTTPException(
                    status_code=response.status_code,
                    detail=response.json().get("detail", "Registration failed")
                )
        except httpx.RequestError:
            raise HTTPException(
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                detail="Authentication service unavailable"
            )

@router.post("/login", response_model=Token)
async def login(form_data: OAuth2PasswordRequestForm = Depends()):
    async with httpx.AsyncClient(timeout=5.0) as client:
        try:
            response = await client.post(
                f"{os.getenv('AUTH_SERVICE_URL', 'http://localhost:8004')}/login",
                data={"username": form_data.username, "password": form_data.password}
            )
            
            if response.status_code == 200:
                return response.json()
            else:
                raise HTTPException(
                    status_code=status.HTTP_401_UNAUTHORIZED,
                    detail="Invalid credentials"
                )
        except httpx.RequestError:
            raise HTTPException(
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
                detail="Authentication service unavailable"
            )

@router.get("/me")
async def get_current_user_info(current_user: dict = Depends(get_current_user)):
    return current_user
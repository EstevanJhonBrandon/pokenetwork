from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager
from app.database import init_db
from app.routes import trades, marketplace, offers
import os

@asynccontextmanager
async def lifespan(app: FastAPI):
    # Startup
    await init_db()
    print("PokéNetwork Trading Service started")
    yield
    # Shutdown
    print("PokéNetwork Trading Service stopped")

app = FastAPI(
    title="PokéNetwork Trading Service",
    description="Servicio de intercambios para PokéNetwork",
    version="1.0.0",
    lifespan=lifespan
)

# CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=os.getenv("ALLOWED_ORIGINS", "http://localhost:3000").split(","),
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Routes
app.include_router(trades.router, prefix="/trades", tags=["trades"])
app.include_router(marketplace.router, prefix="/marketplace", tags=["marketplace"])
app.include_router(offers.router, prefix="/offers", tags=["offers"])

@app.get("/")
async def root():
    return {"message": "PokéNetwork Trading Service"}

@app.get("/health")
async def health_check():
    return {
        "status": "healthy",
        "service": "trading-service",
        "timestamp": "2024-01-01T00:00:00Z"  # En realidad sería datetime.now().isoformat()
    }

@app.get("/admin/stats")
async def admin_stats():
    from app.database import get_db
    from app.models.trade import Trade
    from sqlalchemy import func
    
    async with get_db() as db:
        total_trades = await db.scalar(func.count(Trade.id))
        stmt = select(func.count()).where(Trade.status == TradeStatus.COMPLETED)
        completed_trades = await db.scalar(stmt)
        pending_trades = await db.scalar(func.count(Trade.id).filter(Trade.status == 'pending'))
        
        return {
            "total_trades": total_trades,
            "completed_trades": completed_trades,
            "pending_trades": pending_trades,
            "success_rate": completed_trades / total_trades if total_trades > 0 else 0
        }
from sqlalchemy.ext.asyncio import create_async_engine, AsyncSession
from sqlalchemy.orm import sessionmaker
import os

DATABASE_URL = os.getenv("DATABASE_URL", "postgresql://pokenetwork:pokenetwork_password_2024@localhost:5432/pokenetwork")

engine = create_async_engine(DATABASE_URL, echo=True)
AsyncSessionLocal = sessionmaker(engine, class_=AsyncSession, expire_on_commit=False)

async def get_db():
    async with AsyncSessionLocal() as session:
        try:
            yield session
        finally:
            await session.close()

async def init_db():
    # Aquí irían las migraciones o creación de tablas si el gateway manejara DB
    # Por ahora solo probamos la conexión
    async with AsyncSessionLocal() as session:
        await session.execute("SELECT 1")
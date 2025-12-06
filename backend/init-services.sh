#!/bin/bash

echo "Iniciando servicios de PokéNetwork..."

# Crear redes si no existen
docker network create pokenetwork 2>/dev/null || true

# Iniciar base de datos
echo "Iniciando bases de datos..."
docker-compose up -d postgres mongo redis

# Esperar a que las bases de datos estén listas
echo "Esperando a que las bases de datos estén listas..."
sleep 10

# Iniciar servicios
echo "Iniciando servicios..."
docker-compose up -d social-service trading-service geo-service

# Esperar a que los servicios estén listos
echo "Esperando a que los servicios estén listos..."
sleep 5

# Iniciar API Gateway
echo "Iniciando API Gateway..."
docker-compose up -d api-gateway

echo "Todos los servicios están en ejecución:"
echo "   - API Gateway: http://localhost:8000"
echo "   - Social Service: http://localhost:8001"
echo "   - Trading Service: http://localhost:8002"
echo "   - Geo Service: http://localhost:8003"
echo "   - PostgreSQL: localhost:5432"
echo "   - MongoDB: localhost:27017"
echo "   - Redis: localhost:6379"
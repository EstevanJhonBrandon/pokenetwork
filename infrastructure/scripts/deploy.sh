#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Configuration
ENVIRONMENT=${1:-staging}
AWS_REGION="us-east-1"
PROJECT_NAME="pokenetwork"

echo -e "${GREEN}🚀 Starting deployment for PokéNetwork (${ENVIRONMENT})${NC}"

# Check if AWS CLI is installed
if ! command -v aws &> /dev/null; then
    echo -e "${RED}❌ AWS CLI is not installed${NC}"
    exit 1
fi

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker is not installed${NC}"
    exit 1
fi

# Check if terraform is installed
if ! command -v terraform &> /dev/null; then
    echo -e "${RED}❌ Terraform is not installed${NC}"
    exit 1
fi

# Build and push Docker images
echo -e "${YELLOW}📦 Building and pushing Docker images...${NC}"

# Build API Gateway
echo "Building API Gateway..."
docker build -t ${PROJECT_NAME}-${ENVIRONMENT}/api-gateway:latest -f backend/api-gateway/Dockerfile .
docker tag ${PROJECT_NAME}-${ENVIRONMENT}/api-gateway:latest $(aws ecr describe-repositories --repository-names ${PROJECT_NAME}-${ENVIRONMENT} --query 'repositories[0].repositoryUri' --output text):api-gateway-latest
docker push $(aws ecr describe-repositories --repository-names ${PROJECT_NAME}-${ENVIRONMENT} --query 'repositories[0].repositoryUri' --output text):api-gateway-latest

# Build Social Service
echo "Building Social Service..."
docker build -t ${PROJECT_NAME}-${ENVIRONMENT}/social-service:latest -f backend/social-service/Dockerfile .
docker tag ${PROJECT_NAME}-${ENVIRONMENT}/social-service:latest $(aws ecr describe-repositories --repository-names ${PROJECT_NAME}-${ENVIRONMENT} --query 'repositories[0].repositoryUri' --output text):social-service-latest
docker push $(aws ecr describe-repositories --repository-names ${PROJECT_NAME}-${ENVIRONMENT} --query 'repositories[0].repositoryUri' --output text):social-service-latest

# Build Trading Service
echo "Building Trading Service..."
docker build -t ${PROJECT_NAME}-${ENVIRONMENT}/trading-service:latest -f backend/trading-service/Dockerfile .
docker tag ${PROJECT_NAME}-${ENVIRONMENT}/trading-service:latest $(aws ecr describe-repositories --repository-names ${PROJECT_NAME}-${ENVIRONMENT} --query 'repositories[0].repositoryUri' --output text):trading-service-latest
docker push $(aws ecr describe-repositories --repository-names ${PROJECT_NAME}-${ENVIRONMENT} --query 'repositories[0].repositoryUri' --output text):trading-service-latest

# Build Geo Service
echo "Building Geo Service..."
docker build -t ${PROJECT_NAME}-${ENVIRONMENT}/geo-service:latest -f backend/geo-service/Dockerfile .
docker tag ${PROJECT_NAME}-${ENVIRONMENT}/geo-service:latest $(aws ecr describe-repositories --repository-names ${PROJECT_NAME}-${ENVIRONMENT} --query 'repositories[0].repositoryUri' --output text):geo-service-latest
docker push $(aws ecr describe-repositories --repository-names ${PROJECT_NAME}-${ENVIRONMENT} --query 'repositories[0].repositoryUri' --output text):geo-service-latest

# Build Frontend
echo "Building Frontend..."
docker build -t ${PROJECT_NAME}-${ENVIRONMENT}/frontend:latest -f frontend/Dockerfile .
docker tag ${PROJECT_NAME}-${ENVIRONMENT}/frontend:latest $(aws ecr describe-repositories --repository-names ${PROJECT_NAME}-${ENVIRONMENT} --query 'repositories[0].repositoryUri' --output text):frontend-latest
docker push $(aws ecr describe-repositories --repository-names ${PROJECT_NAME}-${ENVIRONMENT} --query 'repositories[0].repositoryUri' --output text):frontend-latest

# Deploy with Terraform
echo -e "${YELLOW}🏗️  Deploying infrastructure with Terraform...${NC}"

cd infrastructure

# Initialize Terraform
terraform init -reconfigure

# Plan deployment
terraform plan -var-file="environments/${ENVIRONMENT}.tfvars" -out=plan.out

# Apply deployment
echo -e "${YELLOW}⚠️  Applying Terraform plan...${NC}"
terraform apply plan.out

# Get outputs
echo -e "${GREEN}✅ Deployment completed!${NC}"
echo ""
echo -e "${GREEN}🌐 Frontend URL: $(terraform output -raw frontend_url)${NC}"
echo -e "${GREEN}🔗 API URL: $(terraform output -raw api_url)${NC}"
echo -e "${GREEN}📊 Monitoring Dashboard: $(terraform output -raw cloudwatch_dashboard_url)${NC}"
echo ""
echo -e "${YELLOW}📋 Next steps:${NC}"
echo -e "${YELLOW}   1. Configure DNS records for your domains${NC}"
echo -e "${YELLOW}   2. Set up SSL certificates in ACM${NC}"
echo -e "${YELLOW}   3. Configure environment variables in Parameter Store${NC}"
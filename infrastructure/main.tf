# Data sources
data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_caller_identity" "current" {}

data "aws_ecr_authorization_token" "token" {}

data "aws_ecr_repository" "pokenetwork" {
  name = "${var.project_name}-${var.environment}"
}

# Local values
locals {
  name_prefix = "${var.project_name}-${var.environment}"
  
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
  
  container_definitions = {
    api_gateway = templatefile("${path.module}/templates/container_definitions/api_gateway.json", {
      image_url    = "${data.aws_ecr_repository.pokenetwork.repository_url}:api-gateway-latest"
      environment  = var.environment
      region       = var.aws_region
      log_group    = aws_cloudwatch_log_group.pokenetwork.name
    })
    
    social_service = templatefile("${path.module}/templates/container_definitions/social_service.json", {
      image_url    = "${data.aws_ecr_repository.pokenetwork.repository_url}:social-service-latest"
      environment  = var.environment
      region       = var.aws_region
      log_group    = aws_cloudwatch_log_group.pokenetwork.name
    })
    
    trading_service = templatefile("${path.module}/templates/container_definitions/trading_service.json", {
      image_url    = "${data.aws_ecr_repository.pokenetwork.repository_url}:trading-service-latest"
      environment  = var.environment
      region       = var.aws_region
      log_group    = aws_cloudwatch_log_group.pokenetwork.name
    })
    
    geo_service = templatefile("${path.module}/templates/container_definitions/geo_service.json", {
      image_url    = "${data.aws_ecr_repository.pokenetwork.repository_url}:geo-service-latest"
      environment  = var.environment
      region       = var.aws_region
      log_group    = aws_cloudwatch_log_group.pokenetwork.name
    })
    
    frontend = templatefile("${path.module}/templates/container_definitions/frontend.json", {
      image_url    = "${data.aws_ecr_repository.pokenetwork.repository_url}:frontend-latest"
      environment  = var.environment
      region       = var.aws_region
      log_group    = aws_cloudwatch_log_group.pokenetwork.name
    })
  }
}

# Network module
module "network" {
  source = "./modules/network"
  
  name_prefix        = local.name_prefix
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
  environment        = var.environment
  
  tags = local.common_tags
}

# Database module
module "database" {
  source = "./modules/database"
  
  name_prefix          = local.name_prefix
  vpc_id               = module.network.vpc_id
  private_subnet_ids   = module.network.private_subnet_ids
  database_username    = var.database_username
  database_password    = var.database_password
  environment          = var.environment
  
  tags = local.common_tags
  
  depends_on = [module.network]
}

# Storage module (S3 for static assets)
module "storage" {
  source = "./modules/storage"
  
  name_prefix   = local.name_prefix
  environment   = var.environment
  frontend_domain = var.frontend_domain
  
  tags = local.common_tags
}

# Compute module (ECS + Load Balancer)
module "compute" {
  source = "./modules/compute"
  
  name_prefix        = local.name_prefix
  vpc_id             = module.network.vpc_id
  public_subnet_ids  = module.network.public_subnet_ids
  private_subnet_ids = module.network.private_subnet_ids
  environment        = var.environment
  
  # Container configurations
  container_definitions = local.container_definitions
  container_cpu        = var.container_cpu
  container_memory     = var.container_memory
  
  # Auto Scaling
  min_size         = var.min_size
  max_size         = var.max_size
  desired_capacity = var.desired_capacity
  instance_type    = var.instance_type
  
  # Database endpoints
  postgres_endpoint = module.database.postgres_endpoint
  mongodb_endpoint  = module.database.mongodb_endpoint
  redis_endpoint    = module.database.redis_endpoint
  
  # Domain names
  frontend_domain = var.frontend_domain
  api_domain      = var.api_domain
  
  tags = local.common_tags
  
  depends_on = [module.network, module.database]
}

# Monitoring module
module "monitoring" {
  source = "./modules/monitoring"
  
  name_prefix        = local.name_prefix
  environment        = var.environment
  ecs_cluster_name   = module.compute.ecs_cluster_name
  alb_arn            = module.compute.alb_arn
  rds_cluster_id     = module.database.rds_cluster_id
  
  tags = local.common_tags
  
  depends_on = [module.compute, module.database]
}

# CloudWatch Log Group
resource "aws_cloudwatch_log_group" "pokenetwork" {
  name              = "/ecs/${local.name_prefix}"
  retention_in_days = 30
  
  tags = local.common_tags
}

# ECR Repository
resource "aws_ecr_repository" "pokenetwork" {
  name = "${var.project_name}-${var.environment}"
  
  image_scanning_configuration {
    scan_on_push = true
  }
  
  tags = local.common_tags
}

# ECR Lifecycle Policy
resource "aws_ecr_lifecycle_policy" "pokenetwork" {
  repository = aws_ecr_repository.pokenetwork.name
  
  policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep last 30 images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 30
      }
      action = {
        type = "expire"
      }
    }]
  })
}

# SSM Parameter Store for secrets
resource "aws_ssm_parameter" "database_password" {
  name  = "/${local.name_prefix}/database/password"
  type  = "SecureString"
  value = var.database_password
  
  tags = local.common_tags
}

resource "aws_ssm_parameter" "jwt_secret" {
  name  = "/${local.name_prefix}/auth/jwt-secret"
  type  = "SecureString"
  value = var.jwt_secret
  
  tags = local.common_tags
}

resource "aws_ssm_parameter" "mongodb_uri" {
  name  = "/${local.name_prefix}/database/mongodb-uri"
  type  = "String"
  value = "mongodb://${var.database_username}:${var.database_password}@${module.database.mongodb_endpoint}:27017"
  
  tags = local.common_tags
}

resource "aws_ssm_parameter" "postgres_url" {
  name  = "/${local.name_prefix}/database/postgres-url"
  type  = "String"
  value = "postgresql://${var.database_username}:${var.database_password}@${module.database.postgres_endpoint}:5432/pokenetwork"
  
  tags = local.common_tags
}

# IAM Role for ECS Task Execution
resource "aws_iam_role" "ecs_task_execution_role" {
  name = "${local.name_prefix}-ecs-task-execution-role"
  
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
    }]
  })
  
  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_role_policy" {
  role       = aws_iam_role.ecs_task_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role_policy" "ecs_task_execution_custom" {
  name = "${local.name_prefix}-ecs-task-execution-custom"
  role = aws_iam_role.ecs_task_execution_role.id
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ssm:GetParameters",
          "secretsmanager:GetSecretValue",
          "kms:Decrypt"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "${aws_cloudwatch_log_group.pokenetwork.arn}:*"
      }
    ]
  })
}
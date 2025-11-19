output "frontend_url" {
  description = "Frontend URL"
  value       = "https://${var.frontend_domain}"
}

output "api_url" {
  description = "API Gateway URL"
  value       = "https://${var.api_domain}"
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = module.compute.alb_dns_name
}

output "ecr_repository_url" {
  description = "ECR repository URL"
  value       = aws_ecr_repository.pokenetwork.repository_url
}

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = module.compute.ecs_cluster_name
}

output "rds_endpoint" {
  description = "RDS endpoint"
  value       = module.database.postgres_endpoint
  sensitive   = true
}

output "mongodb_endpoint" {
  description = "MongoDB endpoint"
  value       = module.database.mongodb_endpoint
  sensitive   = true
}

output "redis_endpoint" {
  description = "Redis endpoint"
  value       = module.database.redis_endpoint
  sensitive   = true
}

output "cloudwatch_dashboard_url" {
  description = "CloudWatch dashboard URL"
  value       = module.monitoring.dashboard_url
}

output "vpc_id" {
  description = "VPC ID"
  value       = module.network.vpc_id
}

output "security_group_ids" {
  description = "Security group IDs"
  value       = {
    alb     = module.compute.alb_security_group_id
    ecs     = module.compute.ecs_security_group_id
    rds     = module.database.rds_security_group_id
    mongodb = module.database.mongodb_security_group_id
  }
}
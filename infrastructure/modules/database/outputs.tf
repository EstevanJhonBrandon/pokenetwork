output "postgres_endpoint" {
  description = "PostgreSQL cluster endpoint"
  value       = aws_rds_cluster.postgres.endpoint
}

output "mongodb_endpoint" {
  description = "MongoDB cluster endpoint"
  value       = aws_docdb_cluster.mongodb.endpoint
}

output "redis_endpoint" {
  description = "Redis cluster endpoint"
  value       = aws_elasticache_cluster.redis.cache_nodes[0].address
}

output "rds_security_group_id" {
  description = "RDS security group ID"
  value       = aws_security_group.rds.id
}

output "mongodb_security_group_id" {
  description = "MongoDB security group ID"
  value       = aws_security_group.mongodb.id
}

output "redis_security_group_id" {
  description = "Redis security group ID"
  value       = aws_security_group.redis.id
}

output "rds_cluster_id" {
  description = "RDS cluster ID"
  value       = aws_rds_cluster.postgres.id
}
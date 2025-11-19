# PostgreSQL RDS Cluster
resource "aws_rds_cluster" "postgres" {
  cluster_identifier     = "${var.name_prefix}-postgres"
  engine                = "aurora-postgresql"
  engine_version        = "15.3"
  database_name         = "pokenetwork"
  master_username       = var.database_username
  master_password       = var.database_password
  backup_retention_period = 7
  preferred_backup_window = "07:00-09:00"
  skip_final_snapshot   = var.environment == "production" ? false : true
  final_snapshot_identifier = var.environment == "production" ? "${var.name_prefix}-final-snapshot" : null
  deletion_protection   = var.environment == "production"
  
  vpc_security_group_ids = [aws_security_group.rds.id]
  db_subnet_group_name   = aws_db_subnet_group.main.name
  
  tags = merge(var.tags, {
    Name = "${var.name_prefix}-postgres-cluster"
  })
}

resource "aws_rds_cluster_instance" "postgres" {
  count = 2
  
  identifier           = "${var.name_prefix}-postgres-${count.index}"
  cluster_identifier   = aws_rds_cluster.postgres.id
  instance_class       = "db.t4g.medium"
  engine               = aws_rds_cluster.postgres.engine
  engine_version       = aws_rds_cluster.postgres.engine_version
  
  tags = merge(var.tags, {
    Name = "${var.name_prefix}-postgres-instance-${count.index}"
  })
}

# MongoDB DocumentDB Cluster
resource "aws_docdb_cluster" "mongodb" {
  cluster_identifier    = "${var.name_prefix}-mongodb"
  engine               = "docdb"
  master_username      = var.database_username
  master_password      = var.database_password
  backup_retention_period = 7
  preferred_backup_window = "07:00-09:00"
  skip_final_snapshot  = var.environment == "production" ? false : true
  final_snapshot_identifier = var.environment == "production" ? "${var.name_prefix}-final-snapshot" : null
  deletion_protection  = var.environment == "production"
  
  vpc_security_group_ids = [aws_security_group.mongodb.id]
  db_subnet_group_name  = aws_docdb_subnet_group.main.name
  
  tags = merge(var.tags, {
    Name = "${var.name_prefix}-mongodb-cluster"
  })
}

resource "aws_docdb_cluster_instance" "mongodb" {
  count = 2
  
  identifier           = "${var.name_prefix}-mongodb-${count.index}"
  cluster_identifier   = aws_docdb_cluster.mongodb.id
  instance_class       = "db.t4g.medium"
  
  tags = merge(var.tags, {
    Name = "${var.name_prefix}-mongodb-instance-${count.index}"
  })
}

# ElastiCache Redis Cluster
resource "aws_elasticache_cluster" "redis" {
  cluster_id           = "${var.name_prefix}-redis"
  engine               = "redis"
  node_type            = "cache.t4g.micro"
  num_cache_nodes      = 1
  parameter_group_name = "default.redis7"
  port                 = 6379
  security_group_ids   = [aws_security_group.redis.id]
  subnet_group_name    = aws_elasticache_subnet_group.main.name
  
  tags = merge(var.tags, {
    Name = "${var.name_prefix}-redis-cluster"
  })
}

# Database Subnet Groups
resource "aws_db_subnet_group" "main" {
  name       = "${var.name_prefix}-subnet-group"
  subnet_ids = var.private_subnet_ids
  
  tags = merge(var.tags, {
    Name = "${var.name_prefix}-subnet-group"
  })
}

resource "aws_docdb_subnet_group" "main" {
  name       = "${var.name_prefix}-docdb-subnet-group"
  subnet_ids = var.private_subnet_ids
  
  tags = merge(var.tags, {
    Name = "${var.name_prefix}-docdb-subnet-group"
  })
}

resource "aws_elasticache_subnet_group" "main" {
  name       = "${var.name_prefix}-elasticache-subnet-group"
  subnet_ids = var.private_subnet_ids
  
  tags = merge(var.tags, {
    Name = "${var.name_prefix}-elasticache-subnet-group"
  })
}

# Security Groups
resource "aws_security_group" "rds" {
  name        = "${var.name_prefix}-rds-sg"
  description = "Security group for RDS PostgreSQL"
  vpc_id      = var.vpc_id
  
  ingress {
    description     = "PostgreSQL from ECS"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [var.ecs_security_group_id]
  }
  
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  tags = merge(var.tags, {
    Name = "${var.name_prefix}-rds-sg"
  })
}

resource "aws_security_group" "mongodb" {
  name        = "${var.name_prefix}-mongodb-sg"
  description = "Security group for MongoDB"
  vpc_id      = var.vpc_id
  
  ingress {
    description     = "MongoDB from ECS"
    from_port       = 27017
    to_port         = 27017
    protocol        = "tcp"
    security_groups = [var.ecs_security_group_id]
  }
  
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  tags = merge(var.tags, {
    Name = "${var.name_prefix}-mongodb-sg"
  })
}

resource "aws_security_group" "redis" {
  name        = "${var.name_prefix}-redis-sg"
  description = "Security group for Redis"
  vpc_id      = var.vpc_id
  
  ingress {
    description     = "Redis from ECS"
    from_port       = 6379
    to_port         = 6379
    protocol        = "tcp"
    security_groups = [var.ecs_security_group_id]
  }
  
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  tags = merge(var.tags, {
    Name = "${var.name_prefix}-redis-sg"
  })
}
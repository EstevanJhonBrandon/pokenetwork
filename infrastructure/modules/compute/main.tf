# ECS Cluster
resource "aws_ecs_cluster" "main" {
  name = "${var.name_prefix}-cluster"
  
  setting {
    name  = "containerInsights"
    value = "enabled"
  }
  
  tags = var.tags
}

# ECS Task Definitions
resource "aws_ecs_task_definition" "api_gateway" {
  family                   = "${var.name_prefix}-api-gateway"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.container_cpu
  memory                   = var.container_memory
  execution_role_arn       = var.ecs_task_execution_role_arn
  
  container_definitions = var.container_definitions.api_gateway
  
  tags = var.tags
}

resource "aws_ecs_task_definition" "social_service" {
  family                   = "${var.name_prefix}-social-service"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.container_cpu
  memory                   = var.container_memory
  execution_role_arn       = var.ecs_task_execution_role_arn
  
  container_definitions = var.container_definitions.social_service
  
  tags = var.tags
}

resource "aws_ecs_task_definition" "trading_service" {
  family                   = "${var.name_prefix}-trading-service"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.container_cpu
  memory                   = var.container_memory
  execution_role_arn       = var.ecs_task_execution_role_arn
  
  container_definitions = var.container_definitions.trading_service
  
  tags = var.tags
}

resource "aws_ecs_task_definition" "geo_service" {
  family                   = "${var.name_prefix}-geo-service"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.container_cpu
  memory                   = var.container_memory
  execution_role_arn       = var.ecs_task_execution_role_arn
  
  container_definitions = var.container_definitions.geo_service
  
  tags = var.tags
}

resource "aws_ecs_task_definition" "frontend" {
  family                   = "${var.name_prefix}-frontend"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.container_cpu
  memory                   = var.container_memory
  execution_role_arn       = var.ecs_task_execution_role_arn
  
  container_definitions = var.container_definitions.frontend
  
  tags = var.tags
}

# ECS Services
resource "aws_ecs_service" "api_gateway" {
  name            = "${var.name_prefix}-api-gateway"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.api_gateway.arn
  desired_count   = var.desired_capacity
  launch_type     = "FARGATE"
  
  network_configuration {
    security_groups = [aws_security_group.ecs.id]
    subnets         = var.private_subnet_ids
  }
  
  load_balancer {
    target_group_arn = aws_lb_target_group.api.arn
    container_name   = "api-gateway"
    container_port   = 8000
  }
  
  depends_on = [aws_lb_listener.api]
  
  tags = var.tags
}

resource "aws_ecs_service" "social_service" {
  name            = "${var.name_prefix}-social-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.social_service.arn
  desired_count   = var.desired_capacity
  launch_type     = "FARGATE"
  
  network_configuration {
    security_groups = [aws_security_group.ecs.id]
    subnets         = var.private_subnet_ids
  }
  
  service_registries {
    registry_arn = aws_service_discovery_service.social.arn
  }
  
  tags = var.tags
}

resource "aws_ecs_service" "trading_service" {
  name            = "${var.name_prefix}-trading-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.trading_service.arn
  desired_count   = var.desired_capacity
  launch_type     = "FARGATE"
  
  network_configuration {
    security_groups = [aws_security_group.ecs.id]
    subnets         = var.private_subnet_ids
  }
  
  service_registries {
    registry_arn = aws_service_discovery_service.trading.arn
  }
  
  tags = var.tags
}

resource "aws_ecs_service" "geo_service" {
  name            = "${var.name_prefix}-geo-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.geo_service.arn
  desired_count   = var.desired_capacity
  launch_type     = "FARGATE"
  
  network_configuration {
    security_groups = [aws_security_group.ecs.id]
    subnets         = var.private_subnet_ids
  }
  
  service_registries {
    registry_arn = aws_service_discovery_service.geo.arn
  }
  
  tags = var.tags
}

resource "aws_ecs_service" "frontend" {
  name            = "${var.name_prefix}-frontend"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.frontend.arn
  desired_count   = var.desired_capacity
  launch_type     = "FARGATE"
  
  network_configuration {
    security_groups = [aws_security_group.ecs.id]
    subnets         = var.private_subnet_ids
  }
  
  load_balancer {
    target_group_arn = aws_lb_target_group.frontend.arn
    container_name   = "frontend"
    container_port   = 3000
  }
  
  depends_on = [aws_lb_listener.frontend]
  
  tags = var.tags
}

# Application Load Balancer
resource "aws_lb" "main" {
  name               = "${var.name_prefix}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = var.public_subnet_ids
  
  enable_deletion_protection = var.environment == "production"
  
  tags = merge(var.tags, {
    Name = "${var.name_prefix}-alb"
  })
}

# Target Groups
resource "aws_lb_target_group" "api" {
  name        = "${var.name_prefix}-api"
  port        = 8000
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"
  
  health_check {
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 3
    path                = "/health"
    protocol            = "HTTP"
    interval            = 30
  }
  
  tags = var.tags
}

resource "aws_lb_target_group" "frontend" {
  name        = "${var.name_prefix}-frontend"
  port        = 3000
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"
  
  health_check {
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 3
    path                = "/"
    protocol            = "HTTP"
    interval            = 30
  }
  
  tags = var.tags
}

# Listeners
resource "aws_lb_listener" "api" {
  load_balancer_arn = aws_lb.main.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = aws_acm_certificate.api.arn
  
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.api.arn
  }
  
  tags = var.tags
}

resource "aws_lb_listener" "frontend" {
  load_balancer_arn = aws_lb.main.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = aws_acm_certificate.frontend.arn
  
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.frontend.arn
  }
  
  tags = var.tags
}

# HTTP to HTTPS redirect
resource "aws_lb_listener" "http_redirect" {
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "HTTP"
  
  default_action {
    type = "redirect"
    
    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
  
  tags = var.tags
}

# ACM Certificates
resource "aws_acm_certificate" "api" {
  domain_name       = var.api_domain
  validation_method = "DNS"
  
  tags = var.tags
  
  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_acm_certificate" "frontend" {
  domain_name       = var.frontend_domain
  validation_method = "DNS"
  
  tags = var.tags
  
  lifecycle {
    create_before_destroy = true
  }
}

# Security Groups
resource "aws_security_group" "alb" {
  name        = "${var.name_prefix}-alb-sg"
  description = "Security group for ALB"
  vpc_id      = var.vpc_id
  
  ingress {
    description = "HTTPS from anywhere"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  ingress {
    description = "HTTP from anywhere"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  tags = merge(var.tags, {
    Name = "${var.name_prefix}-alb-sg"
  })
}

resource "aws_security_group" "ecs" {
  name        = "${var.name_prefix}-ecs-sg"
  description = "Security group for ECS tasks"
  vpc_id      = var.vpc_id
  
  ingress {
    description     = "HTTP from ALB"
    from_port       = 8000
    to_port         = 8000
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }
  
  ingress {
    description     = "HTTP from ALB"
    from_port       = 3000
    to_port         = 3000
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }
  
  ingress {
    description = "Inter-service communication"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    self        = true
  }
  
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  tags = merge(var.tags, {
    Name = "${var.name_prefix}-ecs-sg"
  })
}

# Service Discovery
resource "aws_service_discovery_private_dns_namespace" "main" {
  name        = "${var.name_prefix}.local"
  description = "Service discovery namespace for ${var.name_prefix}"
  vpc_id      = var.vpc_id
  
  tags = var.tags
}

resource "aws_service_discovery_service" "social" {
  name = "social-service"
  
  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.main.id
    
    dns_records {
      ttl  = 10
      type = "A"
    }
    
    routing_policy = "MULTIVALUE"
  }
  
  health_check_custom_config {
    failure_threshold = 1
  }
  
  tags = var.tags
}

resource "aws_service_discovery_service" "trading" {
  name = "trading-service"
  
  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.main.id
    
    dns_records {
      ttl  = 10
      type = "A"
    }
    
    routing_policy = "MULTIVALUE"
  }
  
  health_check_custom_config {
    failure_threshold = 1
  }
  
  tags = var.tags
}

resource "aws_service_discovery_service" "geo" {
  name = "geo-service"
  
  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.main.id
    
    dns_records {
      ttl  = 10
      type = "A"
    }
    
    routing_policy = "MULTIVALUE"
  }
  
  health_check_custom_config {
    failure_threshold = 1
  }
  
  tags = var.tags
}
#ECR
data "aws_ecr_repository" "ecr" {
  name = "kong-accounts"
}


resource "aws_ecs_cluster" "ecs" {
  name = "${var.project}-cluster"
}

# CloudWatch log group
resource "aws_cloudwatch_log_group" "ecs" {
  name              = "/ecs/${var.project}"
  retention_in_days = 14
}

#Service Discovery
resource "aws_service_discovery_service" "service" {
  name = "${var.project}-service"

  dns_config {
    namespace_id = aws_service_discovery_private_dns_namespace.namespace.id

    dns_records {
      ttl  = 10
      type = "A"
    }

    routing_policy = "MULTIVALUE"
  }

  health_check_custom_config {
    failure_threshold = 1
  }

  tags = {
    Name        = "${var.project}-service-discovery"
    Environment = var.environment
  }
}


# Security Group for tasks (allow from ALB)
resource "aws_security_group" "tasks_sg" {
  name   = "${var.project}-tasks-sg"
  vpc_id = aws_vpc.vpc.id

  ingress {
    description     = "From ALB"
    from_port       = var.container_port
    to_port         = var.container_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project}-tasks-sg" }
}

resource "aws_security_group" "service_security_group" {
  vpc_id = aws_vpc.vpc.id
  name   = "${var.environment}-ecs-service-sg"

  # Rule for ALB traffic
  ingress {
    from_port       = 0
    to_port         = 0
    protocol        = "-1"
    security_groups = [aws_security_group.alb_sg.id]
  }

  # Rule for service-to-service communication
  ingress {
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    self        = true
    description = "Allow communication between services"
  }

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name        = "${var.environment}-service-sg"
    Environment = var.environment
  }
}

# ECS Task Definition
resource "aws_ecs_task_definition" "task" {
  family                   = "${var.project}-task"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "512"
  memory                   = "1024"
  execution_role_arn       = aws_iam_role.ecs_task_execution_role.arn
  task_role_arn            = aws_iam_role.ecs_task_execution_role.arn

  container_definitions = jsonencode([
    {
      name      = "kong_accounts"
      image     = "${data.aws_ecr_repository.ecr.repository_url}:${var.image_tag}"
      essential = true
      portMappings = [
        {
          containerPort = var.container_port
          hostPort      = var.container_port
          protocol      = "tcp"
        }
      ]
      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = "/ecs/${var.project}"
          "awslogs-region"        = var.aws_region
          "awslogs-stream-prefix" = "kong_accounts"
        }
      }
    }
  ])
}



# ECS Service (Fargate)
resource "aws_ecs_service" "service" {
  name             = "${var.project}-service"
  cluster          = aws_ecs_cluster.ecs.id
  task_definition  = aws_ecs_task_definition.task.arn
  desired_count    = var.desired_count
  launch_type      = "FARGATE"
  platform_version = "1.4.0"

  service_registries {
    registry_arn = aws_service_discovery_service.service.arn
  }

  network_configuration {
    subnets          = [for s in aws_subnet.private_subnet : s.id]
    security_groups  = [aws_security_group.tasks_sg.id, aws_security_group.service_security_group.id]
    assign_public_ip = true
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.tg.arn
    container_name   = "kong_accounts"
    container_port   = var.container_port
  }

  depends_on = [aws_lb_listener.https_listener]
}

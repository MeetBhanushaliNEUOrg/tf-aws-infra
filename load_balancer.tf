# Create Target Group for the Application
resource "aws_lb_target_group" "app_target_group" {
  name     = "${var.environment}-target-group"
  port     = var.application_port
  protocol = "HTTP"
  vpc_id   = module.vpc.vpc_id

  health_check {
    path                = "/healthz"
    port                = var.application_port
    protocol            = "HTTP"
    interval            = 150
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200"
  }

  tags = {
    Name        = "${var.environment}-target-group"
    Environment = var.environment
  }
}

# Create Application Load Balancer
resource "aws_lb" "app_load_balancer" {
  name               = "${var.environment}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [module.security_group.load_balancer_sg_id]
  subnets            = module.subnets.public_subnet_ids

  enable_deletion_protection = false

  tags = {
    Name        = "${var.environment}-alb"
    Environment = var.environment
  }
}

# Create HTTP Listener
resource "aws_lb_listener" "http_listener" {
  load_balancer_arn = aws_lb.app_load_balancer.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_target_group.arn
  }
}
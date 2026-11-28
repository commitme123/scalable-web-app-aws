# ALB Target Group
resource "aws_lb_target_group" "web" {
  name     = "scalable-web-app-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    path                = "/health"
    protocol            = "HTTP"
  }

  tags = {
    Name = "scalable-web-app-tg"
  }
}

# ALB
resource "aws_lb" "web" {
  name               = "scalable-web-app-alb"
  internal           = false
  load_balancer_type = "application"
  enable_deletion_protection = false

  subnets = aws_subnet.public[*].id

  security_groups = [aws_security_group.alb.id]

  tags = {
    Name = "scalable-web-app-alb"
  }
}

# ALB Listener
resource "aws_lb_listener" "web" {
  load_balancer_arn = aws_lb.web.id
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.id
  }
}

# IAM Role for EC2 (SSM access)
data "aws_iam_policy" "ssm" {
  arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role" "ec2" {
  name = "scalable-web-app-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = data.aws_iam_policy.ssm.arn
}

resource "aws_iam_instance_profile" "ec2" {
  name = "scalable-web-app-ec2-profile"
  role = aws_iam_role.ec2.name
}

# Launch Template
resource "aws_launch_template" "web" {
  name          = "scalable-web-app-lt"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  key_name      = local.key_name
  iam_instance_profile {
    name = aws_iam_instance_profile.ec2.name
  }

  vpc_security_group_ids = [aws_security_group.ec2.id]

  user_data = base64encode(file("${path.module}/../app/user-data.sh"))

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name        = "scalable-web-app-instance"
      Terraform   = "true"
    }
  }
}

# Auto Scaling Group
resource "aws_autoscaling_group" "web" {
  name                      = "scalable-web-app-asg"
  vpc_zone_identifier       = aws_subnet.private[*].id
  target_group_arns         = [aws_lb_target_group.web.arn]
  health_check_type         = "ELB"
  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }

  min_size = var.min_size
  max_size = var.max_size
  desired_capacity = var.desired_capacity

  tag {
    key                 = "Name"
    value               = "scalable-web-app-asg"
    propagate_at_launch = true
  }

  tag {
    key                 = "Terraform"
    value               = "true"
    propagate_at_launch = true
  }
}

# Target Tracking Scaling Policy (CPU)
resource "aws_autoscaling_policy" "cpu" {
  name                   = "scalable-web-app-cpu-scaling"
  scaling_group_id       = aws_autoscaling_group.web.id
  adjustment_type        = "ChangeInCapacity"
  estimated_instance_warmup = 300
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 70.0
  }
}

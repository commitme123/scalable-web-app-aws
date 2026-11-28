# ALB Security Group
resource "aws_security_group" "alb" {
  name        = "scalable-web-app-alb-sg"
  description = "Allow HTTP/HTTPS inbound"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    security_groups = [aws_security_group.ec2.id]
  }

  tags = {
    Name = "scalable-web-app-alb-sg"
  }
}

# EC2 Security Group
resource "aws_security_group" "ec2" {
  name        = "scalable-web-app-ec2-sg"
  description = "Allow ALB and SSM inbound"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  # SSM Session Manager does not require inbound SSH; it uses outbound HTTPS

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "scalable-web-app-ec2-sg"
  }
}

# RDS Security Group
resource "aws_security_group" "rds" {
  name        = "scalable-web-app-rds-sg"
  description = "Allow EC2 to RDS"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "scalable-web-app-rds-sg"
  }
}

# NACLs (optional baseline)
resource "aws_network_acl" "vpc_nacl" {
  vpc_id = aws_vpc.main.id
  subnet_ids = concat(aws_subnet.public[*].id, aws_subnet.private[*].id)

  ingress {
    rule_no   = 100
    protocol  = "-1"
    action    = "allow"
    cidr_block = "0.0.0.0/0"
    from_port = 0
    to_port   = 65535
  }

  egress {
    rule_no   = 100
    protocol  = "-1"
    action    = "allow"
    cidr_block = "0.0.0.0/0"
    from_port = 0
    to_port   = 65535
  }

  tags = {
    Name = "scalable-web-app-nacl"
  }
}

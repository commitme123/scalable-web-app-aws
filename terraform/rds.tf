# RDS Subnet Group
resource "aws_db_subnet_group" "main" {
  name       = "scalable-web-app-db-subnet-group"
  subnet_ids = aws_subnet.private[*].id

  tags = {
    Name = "scalable-web-app-db-subnet-group"
  }
}

# RDS Instance (Multi-AZ)
resource "aws_db_instance" "main" {
  identifier       = "scalable-web-app-db"
  engine           = "postgres"
  instance_class   = var.db_instance_class
  allocated_storage = 20
  db_name          = var.db_name
  username         = var.db_username
  password         = var.db_password
  multi_az         = true
  publicly_accessible = false
  vpc_security_group_ids = [aws_security_group.rds.id]
  db_subnet_group_name   = aws_db_subnet_group.main.name
  backup_retention_period = 7
  deletion_protection    = false
  skip_final_snapshot    = true

  tags = {
    Name = "scalable-web-app-db"
  }
}

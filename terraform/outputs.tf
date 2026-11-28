output "vpc_id" {
  value = aws_vpc.main.id
}

output "alb_dns_name" {
  value = aws_lb.web.dns_name
}

output "alb_zone_id" {
  value = aws_lb.web.zone_id
}

output "rds_endpoint" {
  value = aws_db_instance.main.endpoint
}

output "asg_name" {
  value = aws_autoscaling_group.web.name
}

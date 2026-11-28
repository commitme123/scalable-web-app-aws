# Deployment Guide

This guide walks you through deploying the Scalable Web Application on AWS using Terraform.

## Architecture Summary

- VPC across 2 Availability Zones with public and private subnets
- ALB in public subnets, EC2 + RDS in private subnets
- NAT Gateway for private subnet outbound access
- Auto Scaling Group with target tracking policy
- Multi-AZ RDS (PostgreSQL)
- AWS WAF + CloudFront (optional, can be enabled via console)
- Systems Manager Session Manager for instance access

## Step 1: Prerequisites

```bash
# AWS CLI
aws configure

# Terraform
terraform --version

# Git
git --version
```

Ensure your IAM user/role has permissions for: EC2, VPC, ALB, ASG, RDS, IAM, Route 53, CloudWatch, SNS, SSM.

## Step 2: Clone and Configure

```bash
git clone https://github.com/your-username/scalable-web-app-aws.git
cd scalable-web-app-aws/terraform
cp variables.tf.example terraform.tfvars  # create your own tfvars
```

Edit `terraform.tfvars` with your values:

```hcl
region        = "us-east-1"
db_password   = "ChangeThisPassword123!"
```

## Step 3: Deploy

```bash
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

## Step 4: Verify

```bash
# Get ALB DNS name
terraform output alb_dns_name

# Visit in browser
curl http://<alb-dns-name>/health
```

Expected response:
```json
{"status": "healthy"}
```

## Step 5: Access Instances via Session Manager

```bash
aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=scalable-web-app-instance" \
  --query "Reservations[].Instances[].InstanceId"

aws ssm start-session --target i-0123456789abcdef0
```

## Step 6: Test Scaling

Generate CPU load:

```bash
# SSH via SSM to an instance, then:
sudo stress-ng --cpu 4 --timeout 300s
```

Watch the ASG in the AWS Console or via CLI:

```bash
aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names scalable-web-app-asg \
  --query "AutoScalingGroups[0].Instances"
```

## Cleanup

```bash
terraform destroy
```

Confirm deletion of all resources when prompted.

## Optional: Route 53 + CloudFront

1. Create a hosted zone in Route 53 for your domain.
2. Create an Alias record pointing to the ALB DNS name.
3. (Optional) Create a CloudFront distribution with the ALB as origin and attach WAF.

## Cost Estimate (us-east-1, on-demand, approximate)

| Resource | Hourly | Monthly (730 hrs) |
|----------|--------|-------------------|
| 2× t3.micro EC2 | ~$0.0216 | ~$15.77 |
| 1× db.t3.micro RDS Multi-AZ | ~$0.036 | ~$26.28 |
| 1× ALB | ~$0.0225 | ~$16.43 |
| 2× NAT Gateway | ~$0.045 ×2 | ~$65.70 |
| Data transfer | variable | variable |

Total (excluding data transfer): ~$125+/month. Destroy resources when not in use.

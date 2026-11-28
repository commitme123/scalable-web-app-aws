# Scalable Web Application with ALB and Auto Scaling on AWS

A production-grade, highly available web application deployed on Amazon EC2 inside a custom VPC, fronted by an Application Load Balancer, scaled with Auto Scaling, backed by Multi-AZ RDS, and protected by AWS WAF and CloudFront.

![Architecture](architecture/solution-architecture.png)

## Overview

This project demonstrates how to build a scalable, highly available web application on AWS using infrastructure-as-code. The architecture spans two Availability Zones with public and private subnets, a NAT Gateway for outbound internet access from private resources, an Application Load Balancer (ALB) distributing traffic to EC2 instances in an Auto Scaling Group, and a Multi-AZ RDS database. All compute sits in private subnets with access via AWS Systems Manager Session Manager — no bastion host required.

## Architecture

The diagram below shows the solution architecture:

```mermaid
flowchart TB
    subgraph Users["Users / Internet"]
        U[User Browser]
    end

    subgraph Route53["Route 53"]
        R53[Alias Record]
    end

    subgraph CloudFront["CloudFront + WAF"]
        CF[CloudFront Distribution]
        WAF[WAF - OWASP Top 10 Rules]
    end

    subgraph ALB["Application Load Balancer"]
        ALB[ALB Listener Rules]
        TG[Target Group]
    end

    subgraph VPC["VPC - us-east-1"]
        direction TB

        subgraph Public["Public Subnets (AZ-1a, AZ-1b)"]
            IGW[Internet Gateway]
            NAT1[NAT Gateway AZ-1a]
            NAT2[NAT Gateway AZ-1b]
        end

        subgraph Private["Private Subnets (AZ-1a, AZ-1b)"]
            direction LR
            subgraph ASG["Auto Scaling Group"]
                EC2a[EC2 Instance AZ-1a]
                EC2b[EC2 Instance AZ-1b]
            end
            RDS[RDS Multi-AZ<br/>Primary + Standby]
        end
    end

    subgraph Management["Management & Observability"]
        SSM[Systems Manager Session Manager]
        CW[CloudWatch + SNS]
    end

    U --> R53
    R53 --> CF
    CF --> WAF
    WAF --> ALB
    ALB --> TG
    TG --> EC2a & EC2b
    EC2a & EC2b --> RDS
    EC2a & EC2b --> NAT1 & NAT2
    NAT1 & NAT2 --> IGW
    EC2a & EC2b -.-> SSM
    ALB & EC2a & EC2b & RDS --> CW
```

### Network Layout

| Tier | Subnet Type | AZs | Resources |
|------|-------------|-----|-----------|
| Public | Public | us-east-1a, us-east-1b | ALB, NAT Gateway, IGW |
| Private | Private | us-east-1a, us-east-1b | EC2 instances, RDS |

### Security Groups

| Resource | Inbound | Outbound |
|----------|---------|----------|
| ALB | HTTP/HTTPS (0.0.0.0/0) | EC2 SG (port 80) |
| EC2 | ALB SG (port 80) | RDS SG (3306/5432), NAT |
| RDS | EC2 SG (3306/5432) | N/A |

## AWS Services Used

| Service | Purpose |
|---------|---------|
| VPC | Isolated network with public/private subnets across 2 AZs |
| Internet Gateway | Public subnet internet access |
| NAT Gateway | Private subnet outbound internet access |
| EC2 + ASG | Web servers in an Auto Scaling Group with launch template |
| ALB | Layer 7 load balancing and target group health checks |
| WAF | Protection against OWASP Top 10 vulnerabilities |
| CloudFront | Edge caching for static assets |
| RDS Multi-AZ | Managed database with automated failover |
| Route 53 | DNS alias record pointing to ALB |
| Systems Manager | Session Manager for bastion-free SSH/SSM access |
| CloudWatch + SNS | Metrics, dashboards, alarms, and notifications |

## Learning Outcomes

1. Design VPCs with correct subnet, route table, and NAT Gateway configurations
2. Build highly available architectures across multiple Availability Zones
3. Configure ALB listener rules and target group health checks
4. Implement Auto Scaling with target tracking and step scaling policies
5. Secure applications with WAF, Security Groups, and private subnets
6. Use Systems Manager Session Manager as a bastion-free access alternative

## Prerequisites

- AWS account with administrator access
- AWS CLI configured (`aws configure`)
- Terraform >= 1.5 installed
- An EC2 key pair in your region (or Terraform will create one)
- Git

## Deployment

### 1. Clone the repository

```bash
git clone https://github.com/your-username/scalable-web-app-aws.git
cd scalable-web-app-aws
```

### 2. Review and set variables

Edit `terraform/terraform.tfvars` (create from `terraform/variables.tf` defaults):

```hcl
region        = "us-east-1"
vpc_cidr      = "10.0.0.0/16"
instance_type = "t3.micro"
desired_capacity = 2
max_size      = 6
```

### 3. Initialize and apply Terraform

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### 4. Verify the deployment

After `terraform apply`, note the ALB DNS name from the outputs:

```bash
terraform output alb_dns_name
```

Visit `http://<alb-dns-name>` in your browser. You should see the sample web application.

### 5. Access instances via Session Manager

```bash
aws ssm start-session --target <instance-id>
```

## Testing

- **High availability:** Stop one EC2 instance; the ALB should continue routing traffic to the healthy instance.
- **Auto Scaling:** Generate CPU load on an instance; verify the ASG launches a new instance after the target tracking policy triggers.
- **Database failover:** Reboot the RDS primary with failover; verify the application reconnects to the standby.

## Cleanup

To avoid ongoing charges, destroy all resources when finished:

```bash
cd terraform
terraform destroy
```

## Optional Deliverable

- **Live URL:** Deployed via Route 53 alias record pointing to the ALB (or CloudFront distribution).
- **Demo video:** Recorded walkthrough showing ALB health checks, Auto Scaling scale-out, and RDS Multi-AZ failover.

## Security

- All compute resources reside in private subnets with no direct internet inbound access.
- AWS WAF rules protect the ALB against common web exploits.
- Security Groups enforce least-privilege network segmentation.
- Systems Manager Session Manager replaces the need for bastion hosts or open SSH ports.

## License

MIT License. See `LICENSE` for details.

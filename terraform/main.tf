terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

# Use a default key pair if none provided
resource "aws_key_pair" "deployer" {
  count       = var.key_name == null ? 1 : 0
  key_name    = "scalable-web-app-${var.region}"
  public_key = file("${path.module}/../app/id_rsa.pub")
}

locals {
  key_name = var.key_name != null ? var.key_name : aws_key_pair.deployer[0].key_name
}

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

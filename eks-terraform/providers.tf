
# Terraform configuration
terraform {
  # Minimum Terraform version required
  required_version = ">= 1.5.7"

  # Providers required by this project
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure AWS provider
provider "aws" {
  # AWS region where resources will be created
  region = var.aws_region
}

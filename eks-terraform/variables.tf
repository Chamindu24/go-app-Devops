
# AWS region for all infrastructure
variable "aws_region" {
  description = "AWS region where EKS will be created"
  type        = string
  default     = "us-east-1"
}

# Name of the Kubernetes cluster
variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = "go-app-cluster"
}

# Kubernetes version used by EKS
variable "cluster_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.37"
}

# EC2 instance type for the worker node
variable "node_instance_type" {
  description = "EC2 instance type for EKS worker nodes"
  type        = string
  default     = "t3.large"
}

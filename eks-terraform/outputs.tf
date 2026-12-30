
# EKS cluster name
output "cluster_name" {
  description = "Name of the EKS cluster"
  value       = module.eks.cluster_name
}

# Kubernetes API endpoint
output "cluster_endpoint" {
  description = "EKS Kubernetes API endpoint"
  value       = module.eks.cluster_endpoint
}

# VPC ID
output "vpc_id" {
  description = "ID of the created VPC"
  value       = module.vpc.vpc_id
}

# Worker node security group
output "node_security_group_id" {
  description = "Security group used by EKS worker nodes"
  value       = module.eks.node_security_group_id
}

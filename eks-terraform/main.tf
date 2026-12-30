
# ==================================================
# VPC MODULE
# ==================================================

module "vpc" {
  # Official Terraform AWS VPC module
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  # VPC name
  name = "go-app-vpc"

  # Private IP address range for the VPC
  cidr = "10.0.0.0/16"

  # Availability Zones
  # Each subnet will be placed in a different AZ
  azs = [
    "us-east-1a",
    "us-east-1b"
  ]

  # Public subnet IP ranges
  public_subnets = [
    "10.0.1.0/24",
    "10.0.2.0/24"
  ]

  # Do not create NAT Gateway
  # Helps avoid additional hourly NAT charges
  enable_nat_gateway = false

  # VPN Gateway is not required for this learning setup
  enable_vpn_gateway = false

  # Automatically assign public IPv4 addresses
  # to instances launched in public subnets
  map_public_ip_on_launch = true

  # Tags used by Kubernetes and AWS load balancer integrations
  public_subnet_tags = {
    "kubernetes.io/role/elb"               = "1"
    "kubernetes.io/cluster/go-app-cluster" = "shared"
  }

  # Resource identification tags
  tags = {
    Project   = "go-app"
    ManagedBy = "Terraform"
  }
}


# ==================================================
# EKS MODULE
# ==================================================

module "eks" {
  # Official Terraform AWS EKS module
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  # EKS cluster name
  name = var.cluster_name

  # Kubernetes version
  kubernetes_version = var.cluster_version

  # Connect EKS to the VPC created above
  vpc_id = module.vpc.vpc_id

  # Use the VPC public subnets
  subnet_ids = module.vpc.public_subnets

  # Allow kubectl to reach the Kubernetes API
  # This does not mean the endpoint is unrestricted:
  # restrict access using the cluster security settings.
  endpoint_public_access = true

  # Give the Terraform cluster creator
  # Kubernetes administrator permissions
  enable_cluster_creator_admin_permissions = true


  # ==================================================
  # EKS ADD-ONS
  # ==================================================

  addons = {
    vpc-cni = {
      most_recent                 = true
      before_compute              = true
      resolve_conflicts_on_create = "OVERWRITE"
      resolve_conflicts_on_update = "OVERWRITE"
    }

    coredns = {
      most_recent = true
    }

    kube-proxy = {
      most_recent = true
    }

    eks-pod-identity-agent = {
      most_recent    = true
      before_compute = true
    }
  }


  # ==================================================
  # MANAGED NODE GROUP
  # ==================================================

  eks_managed_node_groups = {

    go_app_nodes = {

      # Name of the EC2 worker node group
      name = "go-app-nodes"

      # EC2 instance type
      instance_types = [var.node_instance_type]

      # Minimum number of worker nodes
      min_size = 1

      # Maximum number of worker nodes
      max_size = 1

      # Initially create one worker node
      desired_size = 1

      # Place worker nodes in the VPC public subnets
      subnet_ids = module.vpc.public_subnets

      # Use On-Demand EC2 pricing
      capacity_type = "ON_DEMAND"
    }
  }

  # EKS resource tags
  tags = {
    Project   = "go-app"
    ManagedBy = "Terraform"
  }
}

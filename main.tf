terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.29"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.13"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# -------------------------
# NETWORK (VPC, SUBNETS, NAT)
# -------------------------

module "network" {
  source = "./modules/network"

  project          = var.project
  vpc_cidr         = var.vpc_cidr
  azs              = var.azs
  public_subnets   = var.public_subnets
  private_subnets  = var.private_subnets
  database_subnets = var.database_subnets

  single_nat_gateway = true  # cost optimized
  tags               = var.tags
}

# -------------------------
# EKS CLUSTER
# -------------------------

module "eks" {
  source = "./modules/eks"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  vpc_id             = module.network.vpc_id
  private_subnet_ids = module.network.private_subnets
  public_subnet_ids  = module.network.public_subnets

  tags = var.tags
}

# -------------------------
# RDS (PRIMARY + REPLICA)
# -------------------------

module "rds" {
  source = "./modules/rds"

  project          = var.project
  vpc_id           = module.network.vpc_id
  database_subnets = module.network.database_subnets

  db_username = var.db_username
  db_password = var.db_password

  tags = var.tags
}



# -------------------------
# S3 + ECR
# -------------------------

module "s3_ecr" {
  source = "./modules/s3_ecr"

  project = var.project
  tags    = var.tags
}

# -------------------------
# VPC ENDPOINTS
# -------------------------

module "vpc_endpoints" {
  source = "./modules/vpc_endpoints"

  vpc_id             = module.network.vpc_id
  private_subnet_ids = module.network.private_subnets
  security_group_id  = module.rds.db_security_group_id

  tags = var.tags
}

# -------------------------
# SECRETS / PARAMETER STORE
# -------------------------

module "secrets" {
  source = "./modules/secrets"

  project = var.project
  tags    = var.tags
}

# -------------------------
# EKS DATA SOURCES
# -------------------------

data "aws_eks_cluster" "this" {
  name       = module.eks.cluster_name
  depends_on = [module.eks]
}

data "aws_eks_cluster_auth" "this" {
  name       = module.eks.cluster_name
  depends_on = [module.eks]
}



# -------------------------
# KUBERNETES PROVIDER
# -------------------------

provider "kubernetes" {
  host                   = data.aws_eks_cluster.this.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.this.certificate_authority.data)
  token                  = data.aws_eks_cluster_auth.this.token
}


# -------------------------
# HELM PROVIDER
# -------------------------

provider "helm" {
  kubernetes {
    host                   = data.aws_eks_cluster.this.endpoint
    cluster_ca_certificate = base64decode(data.aws_eks_cluster.this.certificate_authority.data)
    token                  = data.aws_eks_cluster_auth.this.token
  }
}




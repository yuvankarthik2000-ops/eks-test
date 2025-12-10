variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-west-1"
}

variable "project" {
  description = "Project name prefix"
  type        = string
  default     = "playerhub"
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "demo-eks"
}

variable "cluster_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.30"
}

variable "vpc_cidr" {
  description = "VPC CIDR"
  type        = string
  default     = "10.0.0.0/16"
}

variable "azs" {
  description = "Availability zones (2 AZ layout)"
  type        = list(string)
  default     = ["us-west-1a", "us-west-1b"]
}

variable "public_subnets" {
  description = "Public subnets (one per AZ)"
  type        = list(string)
  default     = ["10.0.101.0/24", "10.0.102.0/24"]
}

variable "private_subnets" {
  description = "Private subnets for application tier"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "database_subnets" {
  description = "Private subnets for data tier"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]
}

variable "db_username" {
  description = "RDS master username"
  type        = string
  default     = "appuser"
}



variable "tags" {
  description = "Common tags"
  type        = map(string)
  default = {
    Environment = "dev"
    Owner       = "platform-team"
  }
}
variable "db_password" {
  type    = string
  default = "MyDBPass#2024!"
}


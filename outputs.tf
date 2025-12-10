output "vpc_id" {
  value = module.network.vpc_id
}

output "public_subnets" {
  value = module.network.public_subnets
}

output "private_subnets" {
  value = module.network.private_subnets
}

output "database_subnets" {
  value = module.network.database_subnets
}

output "cluster_name" {
  value = module.eks.cluster_name
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}



output "rds_endpoint" {
  value = module.rds.db_endpoint
}



output "artifact_bucket_name" {
  value = module.s3_ecr.artifact_bucket_name
}

output "ecr_repository_urls" {
  value = module.s3_ecr.repository_urls
}

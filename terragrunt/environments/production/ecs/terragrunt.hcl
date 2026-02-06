include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../terraform/modules/ecs"
}

dependency "vpc" {
  config_path = "../../shared/vpc"
}

dependency "alb" {
  config_path = "../../shared/alb"
}

dependency "rds" {
  config_path = "../../shared/rds"
}

dependency "ecr" {
  config_path = "../ecr"
}

inputs = {
  # Shared VPC
  vpc_id             = dependency.vpc.outputs.vpc_id
  private_subnet_ids = dependency.vpc.outputs.private_subnet_ids

  # Shared ALB — production target group
  alb_security_group_id = dependency.alb.outputs.alb_security_group_id
  target_group_arn      = dependency.alb.outputs.production_target_group_arn

  # ECR
  ecr_repository_url = dependency.ecr.outputs.repository_url

  # Production database on shared RDS
  db_address          = dependency.rds.outputs.db_address
  db_port             = dependency.rds.outputs.db_port
  db_name             = dependency.rds.outputs.production_db_name
  db_username         = dependency.rds.outputs.production_db_username
  db_password_ssm_arn = dependency.rds.outputs.production_db_password_ssm_arn

  # Production sizing
  cpu           = 512
  memory        = 1024
  desired_count = 1
}

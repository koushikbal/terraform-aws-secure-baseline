locals {
  name = "${var.project}-dev"
}

module "security_baseline" {
  source = "../../modules/security-baseline"

  name = local.name
}

module "vpc" {
  source = "../../modules/vpc"

  name                 = local.name
  cidr_block           = "10.10.0.0/16"
  az_count             = 2
  single_nat_gateway   = true # one NAT is fine for dev; use one per AZ in prod
  flow_log_kms_key_arn = module.security_baseline.kms_key_arn
}

module "ssm_access" {
  source = "../../modules/ssm-access"

  name   = local.name
  vpc_id = module.vpc.vpc_id
}

module "github_oidc" {
  source = "../../modules/github-oidc"

  role_name           = "${local.name}-github-deploy"
  github_repo         = var.github_repo
  ecr_repository_arns = var.ecr_repository_arns
  ecs_service_arns    = var.ecs_service_arns
  pass_role_arns      = var.pass_role_arns
}

output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "private_subnet_ids" {
  description = "Put app workloads in these subnets"
  value       = module.vpc.private_subnet_ids
}

output "github_deploy_role_arn" {
  description = "Set this as AWS_ROLE_ARN in the GitHub repo"
  value       = module.github_oidc.role_arn
}

output "audit_bucket_name" {
  description = "Where CloudTrail and Config logs go"
  value       = module.security_baseline.audit_bucket_name
}

output "ssm_instance_profile" {
  description = "Instance profile for EC2 instances (SSM access, no SSH)"
  value       = module.ssm_access.instance_profile_name
}

output "mfa_group_name" {
  description = "Add every human IAM user to this group"
  value       = module.security_baseline.mfa_group_name
}

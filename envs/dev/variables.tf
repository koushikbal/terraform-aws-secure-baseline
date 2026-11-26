variable "region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "ca-central-1"
}

variable "project" {
  description = "Project name, used as a prefix for resource names"
  type        = string
  default     = "acme"
}

variable "github_repo" {
  description = "Repository that deploys to this account, as owner/name"
  type        = string
}

variable "ecr_repository_arns" {
  description = "ECR repositories the GitHub deploy role may push to"
  type        = list(string)
}

variable "ecs_service_arns" {
  description = "ECS services the GitHub deploy role may update"
  type        = list(string)
}

variable "pass_role_arns" {
  description = "ECS task and execution roles the deploy role may pass"
  type        = list(string)
}

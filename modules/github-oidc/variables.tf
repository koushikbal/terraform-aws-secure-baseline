variable "role_name" {
  description = "Name of the IAM role GitHub Actions will assume"
  type        = string
}

variable "github_repo" {
  description = "Repository allowed to assume the role, as owner/name"
  type        = string
}

variable "allowed_subjects" {
  description = "Token subjects allowed in, relative to the repo. Defaults to the main branch and any GitHub environment."
  type        = list(string)
  default     = ["ref:refs/heads/main", "environment:*"]
}

variable "create_oidc_provider" {
  description = "Create the GitHub OIDC provider. Set to false if the account already has one."
  type        = bool
  default     = true
}

variable "ecr_repository_arns" {
  description = "ECR repositories the pipeline may push to"
  type        = list(string)
}

variable "ecs_service_arns" {
  description = "ECS services the pipeline may update"
  type        = list(string)
}

variable "pass_role_arns" {
  description = "Task and execution roles the pipeline may hand to ECS"
  type        = list(string)
}

variable "tags" {
  description = "Tags added to every resource"
  type        = map(string)
  default     = {}
}

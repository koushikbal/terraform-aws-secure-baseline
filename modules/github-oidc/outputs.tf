output "role_arn" {
  description = "ARN to set as AWS_ROLE_ARN in GitHub"
  value       = aws_iam_role.deploy.arn
}

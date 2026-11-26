variable "name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "log_retention_days" {
  description = "Days to keep CloudTrail and Config logs in S3 before they expire"
  type        = number
  default     = 365
}

variable "config_rules" {
  description = "AWS managed Config rules to turn on"
  type        = list(string)
  default     = [
    "ROOT_ACCOUNT_MFA_ENABLED",
    "IAM_ROOT_ACCESS_KEY_CHECK",
    "IAM_USER_MFA_ENABLED",
    "INCOMING_SSH_DISABLED",
    "S3_BUCKET_PUBLIC_READ_PROHIBITED",
    "CLOUD_TRAIL_ENABLED",
  ]
}

variable "tags" {
  description = "Tags added to every resource"
  type        = map(string)
  default     = {}
}

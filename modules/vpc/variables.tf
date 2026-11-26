variable "name" {
  description = "Name prefix for all resources"
  type        = string
}

variable "cidr_block" {
  description = "CIDR range for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  description = "How many availability zones to spread subnets across"
  type        = number
  default     = 2
}

variable "single_nat_gateway" {
  description = "Use one NAT gateway for all private subnets (cheaper, less resilient)"
  type        = bool
  default     = true
}

variable "flow_log_retention_days" {
  description = "How long to keep VPC flow logs in CloudWatch"
  type        = number
  default     = 365
}

variable "flow_log_kms_key_arn" {
  description = "KMS key to encrypt the flow log group. Leave null to use the default CloudWatch encryption."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags added to every resource"
  type        = map(string)
  default     = {}
}

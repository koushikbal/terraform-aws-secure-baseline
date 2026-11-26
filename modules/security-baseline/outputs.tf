output "audit_bucket_name" {
  description = "S3 bucket holding CloudTrail and Config logs"
  value       = aws_s3_bucket.audit.id
}

output "cloudtrail_arn" {
  description = "ARN of the CloudTrail trail"
  value       = aws_cloudtrail.this.arn
}

output "guardduty_detector_id" {
  description = "GuardDuty detector ID"
  value       = aws_guardduty_detector.this.id
}

output "mfa_group_name" {
  description = "IAM group that forces MFA. Add every human user to it."
  value       = aws_iam_group.humans.name
}

output "kms_key_arn" {
  description = "KMS key used to encrypt audit logs"
  value       = aws_kms_key.audit.arn
}

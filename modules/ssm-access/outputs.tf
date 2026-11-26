output "instance_profile_name" {
  description = "Attach this instance profile to EC2 instances"
  value       = aws_iam_instance_profile.instance.name
}

output "security_group_id" {
  description = "Security group with no inbound rules"
  value       = aws_security_group.no_inbound.id
}

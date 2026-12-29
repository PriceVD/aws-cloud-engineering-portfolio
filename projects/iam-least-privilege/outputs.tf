output "iam_role_name" {
  description = "Name of the EC2 workload IAM role."
  value       = aws_iam_role.workload.name
}

output "iam_role_arn" {
  description = "ARN of the EC2 workload IAM role."
  value       = aws_iam_role.workload.arn
}

output "instance_profile_name" {
  description = "Instance profile name to associate with an EC2 instance."
  value       = aws_iam_instance_profile.workload.name
}

output "s3_read_only_policy_arn" {
  description = "ARN of the customer-managed S3 read-only policy."
  value       = aws_iam_policy.s3_read_only.arn
}

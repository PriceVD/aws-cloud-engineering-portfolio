output "secret_arn" {
  description = "ARN of the metadata-only Secrets Manager secret."
  value       = aws_secretsmanager_secret.application_credentials.arn
}
output "secret_name" {
  description = "Name of the example secret."
  value       = aws_secretsmanager_secret.application_credentials.name
}
output "workload_role_arn" {
  description = "IAM role ARN allowed to read this one secret."
  value       = aws_iam_role.application.arn
}
output "instance_profile_name" {
  description = "Instance profile name for attaching the workload role to EC2."
  value       = aws_iam_instance_profile.application.name
}

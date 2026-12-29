output "kms_key_arn" {
  description = "ARN of the customer-managed KMS encryption key."
  value       = aws_kms_key.data.arn
}
output "kms_key_alias" {
  description = "Alias identifying the customer-managed KMS key."
  value       = aws_kms_alias.data.name
}
output "encrypted_bucket_name" {
  description = "Name of the S3 bucket configured for default SSE-KMS encryption."
  value       = aws_s3_bucket.encrypted_data.bucket
}
output "workload_role_arn" {
  description = "ARN of the example EC2 workload role with scoped KMS permissions."
  value       = aws_iam_role.workload.arn
}

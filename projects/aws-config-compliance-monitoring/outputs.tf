output "configuration_recorder_name" {
  description = "Name of the AWS Config configuration recorder."
  value       = aws_config_configuration_recorder.main.name
}

output "configuration_bucket_name" {
  description = "S3 bucket receiving AWS Config configuration history and snapshots."
  value       = aws_s3_bucket.config.bucket
}

output "managed_config_rule_names" {
  description = "AWS managed Config rules included in this example."
  value = [
    aws_config_config_rule.s3_public_read.name,
    aws_config_config_rule.encrypted_volumes.name,
    aws_config_config_rule.restricted_ssh.name
  ]
}

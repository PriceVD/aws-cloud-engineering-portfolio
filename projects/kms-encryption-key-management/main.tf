data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

resource "aws_kms_key" "data" {
  description              = "Customer-managed key for portfolio encrypted S3 data"
  key_usage                = "ENCRYPT_DECRYPT"
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  enable_key_rotation      = true
  deletion_window_in_days  = var.kms_key_deletion_window_in_days
  is_enabled               = true
  multi_region             = false

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "EnableAccountIAMPolicies"
      Effect = "Allow"
      Principal = {
        AWS = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root"
      }
      Action   = "kms:*"
      Resource = "*"
    }]
  })

  tags = {
    Project   = "kms-encryption-key-management"
    ManagedBy = "Terraform"
    Purpose   = "S3 data encryption"
  }
}

resource "aws_kms_alias" "data" {
  name          = "alias/portfolio-data-encryption"
  target_key_id = aws_kms_key.data.key_id
}

resource "aws_iam_role" "workload" {
  name = "portfolio-kms-encryption-workload-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
  tags = {
    Project   = "kms-encryption-key-management"
    ManagedBy = "Terraform"
  }
}

resource "aws_iam_policy" "workload_kms" {
  name        = "portfolio-kms-data-cryptographic-operations"
  description = "Allows the example workload role to use only the project KMS key."
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid    = "UseSpecificCustomerManagedKey"
      Effect = "Allow"
      Action = [
        "kms:Encrypt",
        "kms:Decrypt",
        "kms:ReEncryptFrom",
        "kms:ReEncryptTo",
        "kms:GenerateDataKey",
        "kms:GenerateDataKeyWithoutPlaintext",
        "kms:DescribeKey"
      ]
      Resource = aws_kms_key.data.arn
    }]
  })
  tags = {
    Project   = "kms-encryption-key-management"
    ManagedBy = "Terraform"
  }
}

resource "aws_iam_role_policy_attachment" "workload_kms" {
  role       = aws_iam_role.workload.name
  policy_arn = aws_iam_policy.workload_kms.arn
}

resource "aws_s3_bucket" "encrypted_data" {
  bucket        = var.encrypted_bucket_name
  force_destroy = false
  tags = {
    Project   = "kms-encryption-key-management"
    ManagedBy = "Terraform"
    Purpose   = "KMS-encrypted example data"
  }
}

resource "aws_s3_bucket_public_access_block" "encrypted_data" {
  bucket                  = aws_s3_bucket.encrypted_data.id
  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "encrypted_data" {
  bucket = aws_s3_bucket.encrypted_data.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "encrypted_data" {
  bucket = aws_s3_bucket.encrypted_data.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.data.arn
    }
    bucket_key_enabled = true
  }
}

data "aws_iam_policy_document" "encrypted_data" {
  statement {
    sid    = "DenyInsecureTransport"
    effect = "Deny"
    principals {
      type        = "*"
      identifiers = ["*"]
    }
    actions   = ["s3:*"]
    resources = [aws_s3_bucket.encrypted_data.arn, "${aws_s3_bucket.encrypted_data.arn}/*"]
    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "encrypted_data" {
  bucket     = aws_s3_bucket.encrypted_data.id
  policy     = data.aws_iam_policy_document.encrypted_data.json
  depends_on = [aws_s3_bucket_public_access_block.encrypted_data]
}

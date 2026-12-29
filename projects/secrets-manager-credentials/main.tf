resource "aws_secretsmanager_secret" "application_credentials" {
  name                    = var.secret_name
  description             = "Metadata-only example secret; populate its value through an approved secure process."
  recovery_window_in_days = 7
}
resource "aws_secretsmanager_secret_policy" "tls_only" {
  secret_arn = aws_secretsmanager_secret.application_credentials.arn
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "DenyInsecureTransport"
      Effect    = "Deny"
      Principal = "*"
      Action    = "secretsmanager:*"
      Resource  = aws_secretsmanager_secret.application_credentials.arn
      Condition = {
        Bool = { "aws:SecureTransport" = "false" }
      }
    }]
  })
}
resource "aws_iam_role" "application" {
  name = "portfolio-application-secret-reader"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}
resource "aws_iam_policy" "read_application_secret" {
  name        = "portfolio-read-application-secret"
  description = "Allow an example workload to retrieve one named Secrets Manager secret."
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "ReadOnlyOneSecret"
      Effect   = "Allow"
      Action   = ["secretsmanager:DescribeSecret", "secretsmanager:GetSecretValue"]
      Resource = aws_secretsmanager_secret.application_credentials.arn
    }]
  })
}
resource "aws_iam_role_policy_attachment" "application_secret_reader" {
  role       = aws_iam_role.application.name
  policy_arn = aws_iam_policy.read_application_secret.arn
}
resource "aws_iam_instance_profile" "application" {
  name = "portfolio-application-secret-reader"
  role = aws_iam_role.application.name
}

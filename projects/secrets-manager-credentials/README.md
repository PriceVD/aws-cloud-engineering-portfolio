# Secrets Manager and Secure Application Credentials

## Objective

Demonstrate how an application workload can retrieve a secret from AWS Secrets Manager without embedding credentials in source code, Terraform variables, user data or machine images.

This project creates secret metadata and a narrowly scoped workload identity. It deliberately does **not** create a secret value or store any credential.

## Architecture

1. Create a Secrets Manager secret container with a seven-day recovery window.
2. Attach a resource policy that denies requests made without TLS.
3. Create an example IAM role trusted by EC2.
4. Grant that role only `DescribeSecret` and `GetSecretValue` for the one secret.
5. Create an instance profile so the role can be attached to an EC2 workload.

## Resources

- Secrets Manager secret metadata only; no secret version or secret value.
- Secrets Manager resource policy enforcing secure transport.
- EC2-trusted IAM role and customer-managed read policy.
- IAM role-policy attachment and instance profile.

## Secure usage pattern

- Populate the secret value using an approved secure process, such as a controlled deployment pipeline or a one-time administrative action through an authenticated interface.
- Do not commit credentials, API keys, passwords, private keys or secret JSON into Git.
- Attach the instance profile to the intended workload and retrieve the secret at runtime using the AWS SDK and the instance role's temporary credentials.
- Cache secrets only for an appropriate period and handle rotation/retrieval failures safely.
- Ensure the application never logs secret values and that access is monitored.

## Configuration

- Region defaults to af-south-1.
- Secret name defaults to `portfolio/application/database-credentials`.
- The secret uses the AWS-managed Secrets Manager encryption key by default. A customer-managed KMS key can be selected where governance requires it.

## Validation

From the repository root:

~~~powershell
terraform -chdir=projects/secrets-manager-credentials fmt -check
terraform -chdir=projects/secrets-manager-credentials init
terraform -chdir=projects/secrets-manager-credentials validate
terraform -chdir=projects/secrets-manager-credentials plan
~~~

The GitHub Actions workflow runs formatting, provider initialization, validation and an offline plan. It skips live AWS credential/account checks.

## Security and operational considerations

- Secret values are never part of this repository or Terraform state because this configuration does not create a secret version.
- If a secret value is later added through another mechanism, review state exposure and access controls before introducing Terraform-managed secret material.
- The resource policy's TLS deny is a baseline transport control; it does not replace identity-based least privilege or network controls.
- The workload role can read the configured secret only. It cannot create, update, delete or rotate secrets.
- The EC2 trust relationship is an example; adapt it for the actual runtime (Lambda, ECS tasks, EKS workloads or another supported identity).
- Secrets Manager and KMS usage may incur charges. Review current regional pricing and retrieval frequency.

## Scope and limitations

- Creates one secret container but no secret value, rotation schedule or rotation Lambda.
- Does not create an EC2 instance or application.
- Does not grant secret write, delete or rotation permissions.
- Uses the AWS-managed Secrets Manager encryption key by default; no customer-managed KMS key is configured here.
- Does not configure VPC endpoints, cross-account access or organization-wide secrets governance.
- No `terraform apply` has been run; the project is not deployed.
- This is not a complete secrets lifecycle or application security solution.

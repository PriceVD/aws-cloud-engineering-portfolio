# AWS KMS Encryption and Key Management

## Objective

Demonstrate customer-managed encryption at rest for S3 using AWS Key Management Service (KMS), with automatic key rotation, a deliberate key deletion window and narrowly scoped workload permissions.

This is a plan-only infrastructure example. It has **not been applied** and does not represent a deployed key, workload role or encrypted bucket.

## Architecture

1. A regional symmetric customer-managed KMS key is created for encryption and decryption.
2. Automatic key rotation is enabled and key deletion requires a configurable 7-30 day waiting period.
3. An alias provides a stable human-readable reference to the key.
4. An example EC2 workload role receives cryptographic permissions scoped to this key ARN.
5. An S3 bucket uses default SSE-KMS encryption with S3 Bucket Keys, versioning and all S3 public-access-block settings enabled.
6. The bucket policy denies requests that do not use TLS.

## Resources

- KMS key and alias: customer-managed encryption key and alias.
- IAM role, policy and attachment: example EC2 workload identity and key-scoped permissions.
- S3 bucket, public access block, versioning, encryption configuration and bucket policy: protected encrypted data destination.

## Security design

- The KMS key uses the symmetric encryption key spec and ENCRYPT_DECRYPT usage.
- Automatic KMS key rotation is enabled.
- The key policy enables IAM policies in the owning account to delegate key use. Review and further restrict key administration to designated security administrators in a real environment.
- The example workload policy permits only cryptographic actions needed for common data-encryption workflows and scopes them to this key ARN. It does not grant KMS key administration or grant-management actions.
- The S3 bucket defaults to SSE-KMS with this key and enables S3 Bucket Keys to reduce KMS request volume.
- S3 public access is blocked at the bucket level, and insecure transport is denied.
- Bucket versioning supports recovery from accidental overwrites or deletion but is not an immutable archive.
- The example role trusts the EC2 service; no EC2 instance or instance profile is created.

## Configuration

Defaults are illustrative:

- Region: af-south-1
- Bucket: replace-with-globally-unique-kms-bucket (replace with a globally unique bucket name before deployment)
- KMS key deletion waiting period: 30 days

The KMS key is regional and not multi-Region. The bucket name must be globally unique. Review key administrators, key policy, workload trust, data classification, retention and recovery requirements before deployment.

## Validation

Run from the repository root:

~~~powershell
terraform -chdir=projects/kms-encryption-key-management fmt -check
terraform -chdir=projects/kms-encryption-key-management init
terraform -chdir=projects/kms-encryption-key-management validate
terraform -chdir=projects/kms-encryption-key-management plan
~~~

The GitHub Actions workflow performs formatting, provider initialization, validation and an offline plan. It skips live AWS credential and account checks for CI validation.

## Operational considerations

- KMS keys incur charges; KMS API requests and S3 storage/requests may also incur costs. Review current regional pricing and expected request volume.
- Key rotation does not re-encrypt existing ciphertext with a new key ID; KMS retains prior key material so existing ciphertext remains decryptable.
- Schedule key deletion only after confirming that dependent data has been re-encrypted, migrated or is no longer required. A pending-deletion key cannot be used for cryptographic operations.
- Ensure the workload has necessary S3 permissions as well as KMS permissions. This project intentionally does not grant S3 object access.
- For production, separate key administrators from key users, consider permissions boundaries and organization controls, monitor KMS and S3 activity, and test recovery procedures.
- The KMS key policy and workload IAM policy are examples, not a complete enterprise key-governance model.

## Scope and limitations

- One AWS Region; no multi-Region key, organization-wide key governance or centralized key administration.
- No EC2 instance, instance profile, application, S3 objects or data migration is created.
- No S3 object-read/write IAM policy is included.
- No CloudTrail integration is created here; review the separate CloudTrail portfolio project for audit logging patterns.
- No KMS grants, custom key administrators, external key store, imported key material or automated rotation workflow beyond native KMS rotation.
- No terraform apply has been run; CI does not connect to an AWS account or validate live encryption behavior.
- This project is not a security audit, penetration test or compliance certification.

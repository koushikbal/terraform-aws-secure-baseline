# Terraform AWS Secure Baseline

[![Terraform](https://github.com/koushikbal/terraform-aws-secure-baseline/actions/workflows/terraform.yml/badge.svg)](https://github.com/koushikbal/terraform-aws-secure-baseline/actions/workflows/terraform.yml)

The Terraform I'd put in a new AWS account before anything else gets deployed. It covers the things I keep finding missing when I review AWS accounts: no audit trail, admin access handed out freely, users without MFA, SSH open to the internet, and CI pipelines running on long-lived access keys.

It's split into small modules so you can take one piece without the rest.

## What it sets up

```mermaid
flowchart TB
    subgraph Account[AWS account]
        subgraph VPC[VPC across 2 AZs]
            PUB[Public subnets<br/>load balancers, NAT]
            PRIV[Private subnets<br/>app workloads]
            FL[VPC flow logs]
        end
        CT[CloudTrail<br/>all regions] --> S3[(Audit bucket)]
        CT --> CWL[CloudWatch Logs]
        CFG[AWS Config + rules] --> S3
        GD[GuardDuty]
        KMS[KMS key]
        KMS -.encrypts.-> CT
        KMS -.encrypts.-> CWL
        KMS -.encrypts.-> FL
    end
    GH[GitHub Actions] -- OIDC, no keys --> ROLE[Deploy role<br/>least privilege]
    DEV[Engineers] -- SSM Session Manager --> PRIV
```

| Module | What it does |
|---|---|
| `vpc` | VPC with public and private subnets across AZs, NAT gateway, VPC flow logs to an encrypted log group, and the default security group stripped of all rules |
| `security-baseline` | Multi-region CloudTrail with log file validation, GuardDuty, AWS Config with managed rules, a KMS key for audit logs, a locked-down audit bucket, an IAM password policy, and a group that blocks everything until the user turns on MFA |
| `github-oidc` | Lets GitHub Actions deploy without access keys. The role only trusts one repo (main branch or GitHub environments) and can only push to specific ECR repos and update specific ECS services |
| `ssm-access` | Instance profile and a security group with zero inbound rules, so shell access goes through SSM Session Manager instead of SSH |

## AWS Config rules turned on

- Root account has MFA
- Root account has no access keys
- Every IAM user has MFA
- No security group allows SSH from anywhere
- No S3 bucket allows public reads
- CloudTrail is enabled

## Usage

```bash
cd envs/dev
cp terraform.tfvars.example terraform.tfvars   # fill in your repo and ARNs
terraform init
terraform plan
terraform apply
```

After applying:

1. Copy the `github_deploy_role_arn` output into your GitHub repo as `AWS_ROLE_ARN`. It plugs straight into my [CI/CD pipeline repo](https://github.com/koushikbal/cicd-github-actions-ecs).
2. Add every human IAM user to the group in the `mfa_group_name` output.
3. Launch EC2 instances with the `ssm_instance_profile` and the no-inbound security group, then connect with `aws ssm start-session --target <instance-id>`.

For a shared or production setup, turn on the S3 backend in `envs/dev/versions.tf` so state isn't kept on a laptop.

## CI checks

Every push and pull request runs:

- `terraform fmt -check`
- `terraform init` and `terraform validate`
- `tflint` with the recommended ruleset
- `checkov` security scan

Checkov passes 213 checks. The 11 skipped checks are documented inline next to the resource with the reason. For example, the audit bucket doesn't log access to itself because that would create a loop.

## Layout

```
modules/
  vpc/
  security-baseline/
  github-oidc/
  ssm-access/
envs/
  dev/              wires the modules together for one account
.github/workflows/  fmt, validate, tflint, checkov
```

## Design choices

- **OIDC for CI.** Access keys in GitHub secrets get copied around and never rotated. A role that only one repo can assume, for a one-hour session, removes that whole problem.
- **SSM instead of SSH.** No open port 22, no key pairs to lose, and every session is recorded in CloudTrail.
- **MFA enforced by policy, not by trust.** The MFA group denies everything except setting up MFA until the user signs in with it.
- **Private subnets don't hand out public IPs.** Only load balancers and NAT gateways sit in public subnets.
- **Cost-aware defaults.** `single_nat_gateway = true` for dev saves running a NAT per AZ. Flip it for prod.

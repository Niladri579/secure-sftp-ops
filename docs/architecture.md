# Architecture

## Overview

```
                    ┌─────────────────────────────┐
                    │   GitHub Actions (trigger)   │
                    │  workflow_dispatch, choice:  │
                    │     cloud_provider           │
                    └──────────────┬───────────────┘
                                   │
                     OIDC token (short-lived, per-run)
                                   │
              ┌────────────────────┴────────────────────┐
              ▼                                          ▼
   terraform/environments/azure          terraform/environments/aws
              │                                          │
              ▼                                          ▼
   terraform/modules/azure-sftp-vm       terraform/modules/aws-sftp-ec2
              │                                          │
              └────────────────────┬─────────────────────┘
                                   ▼
                terraform/modules/common-sftp-config
          (sshd_config template, chroot layout, user schema)
```

## Design principles

1. **Cloud-agnostic core, provider-specific edges.** The operational surface
   (what a "provision", "enable user", or "offboard" action means) is identical
   across clouds. Only the underlying compute/network provisioning differs.
2. **OpenSSH-native.** No proprietary managed-transfer lock-in required — the
   toolkit targets plain OpenSSH on Linux or Windows Server, so it works
   whether you're on a $5/month VM or an enterprise VNet.
3. **No long-lived cloud credentials in CI.** Both the Azure and AWS paths
   authenticate via OIDC federation (`azure/login` and
   `aws-actions/configure-aws-credentials` with `role-to-assume`), scoped to
   this repo and environment only.
4. **Auditable by default.** Every provision/enable/offboard run leaves a
   GitHub Actions run log tied to the actor who triggered it — this is your
   access audit trail without needing a separate system.

## Module responsibilities

| Module | Responsibility |
|---|---|
| `azure-sftp-vm` | Azure VM, NSG, disk, and Azure AD-based OIDC federation for the VM's identity |
| `aws-sftp-ec2` | EC2 instance, Security Group, EBS volume; optional AWS Transfer Family submodule for a fully managed alternative |
| `common-sftp-config` | Shared `sshd_config` template, chroot directory layout, per-user home directory schema — this is what keeps behavior identical across clouds |

## OIDC setup

### Azure
1. Register an App Registration, add a Federated Credential scoped to
   `repo:Niladri5/secure-sftp-ops:ref:refs/heads/main` (or per-environment).
2. Grant the App's Service Principal `Contributor` on the target resource
   group only — not subscription-wide.
3. Store `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID` as
   repo/environment **variables** (not secrets — these are not sensitive on
   their own with OIDC).

### AWS
1. Create an IAM OIDC identity provider for `token.actions.githubusercontent.com`
   (skip if one already exists in the account).
2. Create an IAM role with a trust policy scoped to this repo, granting only
   the EC2/VPC/Transfer Family permissions the module needs.
3. Store the role ARN as `AWS_ROLE_ARN`.

## Known constraints

See [`SECURITY.md`](SECURITY.md) for the two production gotchas this toolkit
bakes in fixes for: the Windows `authorized_keys` path mismatch, and the
ChrootDirectory permission requirement.

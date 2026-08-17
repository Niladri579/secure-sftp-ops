# secure-sftp-ops

Cloud-agnostic SFTP lifecycle automation, driven entirely through GitHub Actions.

Provision, enable, whitelist, audit, and offboard SFTP users on **Azure** or **AWS**
VMs using OpenSSH — with the same workflow interface regardless of cloud provider.

## Why this exists

Most SFTP automation guides assume one cloud and one CI tool. In practice, teams
running enterprise file-transfer infrastructure need:

- A **single operational interface** (GitHub Actions) regardless of which cloud a
  given customer/environment sits on
- **No long-lived cloud credentials** in CI — OIDC federation only
- A clear, auditable trail of who was provisioned, when, and from which IP
- Documented answers to the sharp edges that don't show up until production
  (see [`docs/SECURITY.md`](docs/SECURITY.md))

## What's included

| Workflow | Purpose |
|---|---|
| `sftp-provision.yml` | Stand up a new SFTP VM (Azure or AWS) via Terraform |
| `sftp-enable.yml` | Create/enable an SFTP user on an existing host |
| `sftp-offboard.yml` | Disable a user's access and archive their home directory |
| `sftp-whitelist-ip.yml` | Add an IP to the NSG / Security Group allow-list |
| `sftp-list-ips.yml` | Report currently whitelisted IPs for an environment |

Each workflow takes a `cloud_provider` input (`azure` | `aws`) and dispatches to the
matching Terraform module — same YAML surface, different backend.

## Architecture

See [`docs/architecture.md`](docs/architecture.md) for the full diagram and module
breakdown.

```
GitHub Actions (workflow_dispatch)
        │
        ▼
 terraform/environments/{azure,aws}
        │
        ▼
 terraform/modules/{azure-sftp-vm,aws-sftp-ec2}
        │
        ▼
 terraform/modules/common-sftp-config   (shared sshd_config, chroot, user schema)
```

## Quickstart

1. Fork/clone this repo.
2. Set up OIDC trust between this repo and your Azure subscription and/or AWS
   account (see `docs/architecture.md#oidc-setup`).
3. Populate the required GitHub Actions secrets/variables (see table below).
4. Run `sftp-provision.yml` via **Actions → Run workflow**, choosing your cloud.
5. Run `sftp-enable.yml` to create your first user.

### Required repo configuration

| Name | Type | Used by |
|---|---|---|
| `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID` | Variables | Azure OIDC login |
| `AWS_ROLE_ARN` | Variable | AWS OIDC login |
| `SFTP_ADMIN_SSH_PUBKEY` | Secret | Bootstrap admin key on new VMs |

No cloud secret keys are stored — both providers authenticate via short-lived OIDC
tokens minted per workflow run.

## Status

Early-stage OSS scaffold. Azure path is closest to production-tested; AWS path
(raw EC2 + optional AWS Transfer Family) is newer and welcomes issues/PRs.

## License

MIT — see [`LICENSE`](LICENSE).

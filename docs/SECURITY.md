# Security notes & known gotchas

## Reporting a vulnerability

Please open a private security advisory via GitHub's "Report a vulnerability"
tab rather than a public issue.

## Known gotchas this toolkit accounts for

### 1. Windows OpenSSH `authorized_keys` path mismatch

On Windows Server, tooling that provisions a user's SSH key often writes to:

```
C:\ProgramData\ssh\authorized_keys\<username>
```

...but `sshd` on a default Windows OpenSSH install actually reads from:

```
C:\Users\<username>\.ssh\authorized_keys
```

**unless** the user is a member of the local Administrators group, in which
case `sshd` intentionally reads *only* from the `ProgramData` path for
security reasons (Windows OpenSSH's `Match Group administrators` behavior).

This toolkit's `provision_user.sh` / Terraform user-data resolves the correct
path based on whether the account is an admin, and writes to both when
ambiguous, to avoid silent SFTP login failures.

### 2. ChrootDirectory permission requirement

When `ChrootDirectory` is set (required for SFTP-only jailed users), OpenSSH
requires that **every directory in the chroot path up to and including the
chroot root** be owned by `root` (or the configured owner) and **not
group/world-writable** — but the user still needs explicit read+execute on
their own subdirectory, or logins fail with a generic "broken pipe" /
permission error that gives no useful diagnostic.

This is easy to miss when the chroot root lives on a secondary volume (e.g. a
`G:` drive or an attached data disk) rather than the OS disk, since default
ACLs differ. `common-sftp-config` templates the correct ACL/permission set
for both Linux (`chmod`/`chown`) and Windows (`icacls`) chroot roots.

## Credential handling

- No cloud credentials are stored as long-lived secrets — see OIDC setup in
  `architecture.md`.
- SSH host keys are generated per-VM at provision time, never checked into
  the repo.
- `SFTP_ADMIN_SSH_PUBKEY` (a **public** key, safe to store as a secret for
  convenience) is the only bootstrap credential required.

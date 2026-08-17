#!/usr/bin/env bash
# provision_user.sh
# Creates/enables an SFTP-only chrooted user on a Linux OpenSSH host.
# For Windows targets, see docs/SECURITY.md for the equivalent PowerShell
# path resolution logic — Windows provisioning uses the icacls-based
# variant of this script (scripts/provision_user.ps1, not yet included).

set -euo pipefail

USERNAME=""
PUBKEY=""
CLOUD=""
CHROOT_ROOT="/data/sftp"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --username) USERNAME="$2"; shift 2 ;;
    --pubkey) PUBKEY="$2"; shift 2 ;;
    --cloud) CLOUD="$2"; shift 2 ;;
    *) echo "Unknown arg: $1"; exit 1 ;;
  esac
done

if [[ -z "$USERNAME" || -z "$PUBKEY" ]]; then
  echo "Usage: provision_user.sh --username <name> --pubkey <ssh-pubkey> --cloud <azure|aws>"
  exit 1
fi

echo "Provisioning SFTP user '$USERNAME' on cloud=$CLOUD"

# 1. Create user with no shell (SFTP-only)
useradd -m -d "$CHROOT_ROOT/$USERNAME" -s /usr/sbin/nologin "$USERNAME" || \
  echo "User may already exist, continuing"

# 2. Set up chroot-compliant ownership (see docs/SECURITY.md gotcha #2)
mkdir -p "$CHROOT_ROOT/$USERNAME/upload"
chown root:root "$CHROOT_ROOT/$USERNAME"
chmod 755 "$CHROOT_ROOT/$USERNAME"
chown "$USERNAME:$USERNAME" "$CHROOT_ROOT/$USERNAME/upload"
chmod 750 "$CHROOT_ROOT/$USERNAME/upload"

# 3. Install the user's public key
mkdir -p "$CHROOT_ROOT/$USERNAME/.ssh"
echo "$PUBKEY" > "$CHROOT_ROOT/$USERNAME/.ssh/authorized_keys"
chown -R "$USERNAME:$USERNAME" "$CHROOT_ROOT/$USERNAME/.ssh"
chmod 700 "$CHROOT_ROOT/$USERNAME/.ssh"
chmod 600 "$CHROOT_ROOT/$USERNAME/.ssh/authorized_keys"

echo "Done. User '$USERNAME' can now connect via SFTP only."

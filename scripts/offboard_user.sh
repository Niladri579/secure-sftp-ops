#!/usr/bin/env bash
# offboard_user.sh
# Disables an SFTP user's access, optionally archiving their home directory.

set -euo pipefail

USERNAME=""
CLOUD=""
ARCHIVE="true"
CHROOT_ROOT="/data/sftp"
ARCHIVE_DEST="/data/sftp-archive"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --username) USERNAME="$2"; shift 2 ;;
    --cloud) CLOUD="$2"; shift 2 ;;
    --archive) ARCHIVE="$2"; shift 2 ;;
    *) echo "Unknown arg: $1"; exit 1 ;;
  esac
done

if [[ -z "$USERNAME" ]]; then
  echo "Usage: offboard_user.sh --username <name> --cloud <azure|aws> [--archive true|false]"
  exit 1
fi

echo "Offboarding SFTP user '$USERNAME' on cloud=$CLOUD (archive=$ARCHIVE)"

# 1. Revoke SSH access immediately
if [[ -f "$CHROOT_ROOT/$USERNAME/.ssh/authorized_keys" ]]; then
  mv "$CHROOT_ROOT/$USERNAME/.ssh/authorized_keys" \
     "$CHROOT_ROOT/$USERNAME/.ssh/authorized_keys.revoked.$(date +%s)"
fi

# 2. Lock the account as a defense-in-depth measure
usermod -L "$USERNAME" || true

# 3. Optionally archive the home directory before any later cleanup
if [[ "$ARCHIVE" == "true" ]]; then
  mkdir -p "$ARCHIVE_DEST"
  tar -czf "$ARCHIVE_DEST/${USERNAME}_$(date +%Y%m%d%H%M%S).tar.gz" \
    -C "$CHROOT_ROOT" "$USERNAME"
  echo "Archived home directory for '$USERNAME' to $ARCHIVE_DEST"
fi

echo "Done. User '$USERNAME' access revoked."

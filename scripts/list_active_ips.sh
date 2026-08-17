#!/usr/bin/env bash
# list_active_ips.sh
# Reports currently whitelisted IPs/CIDRs for the SFTP host's firewall.

set -euo pipefail

CLOUD=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --cloud) CLOUD="$2"; shift 2 ;;
    *) echo "Unknown arg: $1"; exit 1 ;;
  esac
done

if [[ -z "$CLOUD" ]]; then
  echo "Usage: list_active_ips.sh --cloud <azure|aws>"
  exit 1
fi

echo "## Active SFTP allow-list ($CLOUD)"
echo ""

case "$CLOUD" in
  azure)
    # az network nsg rule list --nsg-name <nsg-name> --resource-group <rg> \
    #   --query "[].{Label:name, CIDR:sourceAddressPrefix}" -o table
    echo "(integration point: az network nsg rule list)"
    ;;
  aws)
    # aws ec2 describe-security-group-rules \
    #   --filters Name=group-id,Values=<sg-id> \
    #   --query "SecurityGroupRules[].{Label:Tags[?Key=='label']|[0].Value, CIDR:CidrIpv4}" \
    #   --output table
    echo "(integration point: aws ec2 describe-security-group-rules)"
    ;;
  *)
    echo "Unsupported cloud: $CLOUD"
    exit 1
    ;;
esac

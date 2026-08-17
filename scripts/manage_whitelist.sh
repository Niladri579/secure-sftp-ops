#!/usr/bin/env bash
# manage_whitelist.sh
# Adds or removes an IP/CIDR from the cloud-native firewall for the SFTP host.
# Azure -> Network Security Group rule
# AWS   -> Security Group ingress rule

set -euo pipefail

ACTION="add"
CIDR=""
LABEL=""
CLOUD=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --action) ACTION="$2"; shift 2 ;;
    --cidr) CIDR="$2"; shift 2 ;;
    --label) LABEL="$2"; shift 2 ;;
    --cloud) CLOUD="$2"; shift 2 ;;
    *) echo "Unknown arg: $1"; exit 1 ;;
  esac
done

if [[ -z "$CIDR" || -z "$CLOUD" ]]; then
  echo "Usage: manage_whitelist.sh --action <add|remove> --cidr <cidr> --label <label> --cloud <azure|aws>"
  exit 1
fi

case "$CLOUD" in
  azure)
    echo "Updating Azure NSG rule: $ACTION $CIDR ($LABEL)"
    # az network nsg rule create/update --name "sftp-allow-${LABEL}" \
    #   --nsg-name <nsg-name> --resource-group <rg> \
    #   --priority <auto-assigned> --source-address-prefixes "$CIDR" \
    #   --destination-port-ranges 22 --access Allow --protocol Tcp
    ;;
  aws)
    echo "Updating AWS Security Group: $ACTION $CIDR ($LABEL)"
    # aws ec2 authorize-security-group-ingress \
    #   --group-id <sg-id> --protocol tcp --port 22 \
    #   --cidr "$CIDR" --tag-specifications \
    #   "ResourceType=security-group-rule,Tags=[{Key=label,Value=$LABEL}]"
    ;;
  *)
    echo "Unsupported cloud: $CLOUD"
    exit 1
    ;;
esac

echo "Done."

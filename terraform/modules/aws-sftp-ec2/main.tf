terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# --- Raw EC2 path (self-managed OpenSSH, mirrors the Azure module) ---

resource "aws_security_group" "sftp" {
  count       = var.mode == "ec2" ? 1 : 0
  name        = "sg-sftp-${var.environment_name}"
  description = "SFTP access - rules added exclusively via sftp-whitelist-ip.yml"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  # No default ingress rule — see azure-sftp-vm/main.tf for the same
  # deliberate omission and rationale.
}

resource "aws_instance" "sftp" {
  count                  = var.mode == "ec2" ? 1 : 0
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.sftp[0].id]
  key_name                    = var.key_pair_name
  associate_public_ip_address = true

  user_data = templatefile(
    "${path.module}/../common-sftp-config/templates/cloud-init.tpl",
    { chroot_root = "/data/sftp" }
  )

  tags = {
    Name        = "ec2-sftp-${var.environment_name}"
    environment = var.environment_name
  }
}

# --- Managed alternative: AWS Transfer Family ---
# For teams that would rather not run/patch an EC2 box at all.
# Uses the same common-sftp-config user schema conceptually, but
# provisioning/offboarding hits the Transfer Family API instead of SSH.

resource "aws_transfer_server" "sftp" {
  count                  = var.mode == "transfer_family" ? 1 : 0
  identity_provider_type = "SERVICE_MANAGED"
  protocols              = ["SFTP"]
  endpoint_type          = "PUBLIC"

  tags = {
    Name        = "transfer-sftp-${var.environment_name}"
    environment = var.environment_name
  }
}

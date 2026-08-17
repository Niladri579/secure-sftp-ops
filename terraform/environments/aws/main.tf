terraform {
  required_version = ">= 1.5"
  backend "s3" {
    # Configure via -backend-config in CI, or fill in directly:
    # bucket = "tfstate-secure-sftp-ops"
    # key    = "secure-sftp-ops/aws.tfstate"
    # region = "ap-south-1"
  }
}

provider "aws" {
  region = var.aws_region
}

variable "environment_name" {
  type = string
}

variable "admin_ssh_pubkey" {
  type = string
}

variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "key_pair_name" {
  type = string
}

module "sftp" {
  source            = "../../modules/aws-sftp-ec2"
  environment_name  = var.environment_name
  vpc_id            = var.vpc_id
  subnet_id         = var.subnet_id
  key_pair_name     = var.key_pair_name
}

output "public_ip" {
  value = module.sftp.public_ip
}

output "security_group_id" {
  value = module.sftp.security_group_id
}

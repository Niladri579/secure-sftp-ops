terraform {
  required_version = ">= 1.5"
  backend "azurerm" {
    # Configure via -backend-config in CI, or fill in directly:
    # resource_group_name  = "rg-tfstate"
    # storage_account_name = "sttfstatesftp"
    # container_name        = "tfstate"
    # key                    = "secure-sftp-ops/azure.tfstate"
  }
}

provider "azurerm" {
  features {}
}

variable "environment_name" {
  type = string
}

variable "admin_ssh_pubkey" {
  type = string
}

module "sftp" {
  source            = "../../modules/azure-sftp-vm"
  environment_name  = var.environment_name
  admin_ssh_pubkey  = var.admin_ssh_pubkey
}

output "public_ip" {
  value = module.sftp.public_ip
}

output "nsg_id" {
  value = module.sftp.nsg_id
}

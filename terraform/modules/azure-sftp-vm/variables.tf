variable "environment_name" {
  type        = string
  description = "Logical environment name, e.g. client-prod"
}

variable "location" {
  type        = string
  default     = "centralindia"
  description = "Azure region"
}

variable "vm_size" {
  type        = string
  default     = "Standard_B2s"
  description = "VM SKU"
}

variable "admin_ssh_pubkey" {
  type        = string
  description = "Bootstrap admin public SSH key"
}

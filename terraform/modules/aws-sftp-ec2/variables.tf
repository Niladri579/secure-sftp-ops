variable "environment_name" {
  type        = string
  description = "Logical environment name, e.g. client-prod"
}

variable "mode" {
  type        = string
  default     = "ec2"
  description = "ec2 (self-managed OpenSSH) or transfer_family (fully managed)"
  validation {
    condition     = contains(["ec2", "transfer_family"], var.mode)
    error_message = "mode must be 'ec2' or 'transfer_family'."
  }
}

variable "ami_id" {
  type        = string
  default     = "" # supply a current Ubuntu 22.04 AMI ID for your region
  description = "AMI ID for the SFTP EC2 instance (ec2 mode only)"
}

variable "instance_type" {
  type    = string
  default = "t3.small"
}

variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "key_pair_name" {
  type        = string
  description = "EC2 key pair name for bootstrap access (ec2 mode only)"
}

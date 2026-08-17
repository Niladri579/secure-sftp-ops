output "public_ip" {
  value       = var.mode == "ec2" ? try(aws_instance.sftp[0].public_ip, null) : null
  description = "Public IP of the SFTP EC2 instance (ec2 mode only)"
}

output "security_group_id" {
  value       = var.mode == "ec2" ? try(aws_security_group.sftp[0].id, null) : null
  description = "Security Group ID, used by sftp-whitelist-ip.yml"
}

output "transfer_server_endpoint" {
  value       = var.mode == "transfer_family" ? try(aws_transfer_server.sftp[0].endpoint, null) : null
  description = "AWS Transfer Family endpoint (transfer_family mode only)"
}

output "public_ip" {
  value       = azurerm_public_ip.sftp.ip_address
  description = "Public IP of the SFTP VM"
}

output "nsg_id" {
  value       = azurerm_network_security_group.sftp.id
  description = "NSG ID, used by sftp-whitelist-ip.yml"
}

output "resource_group" {
  value = azurerm_resource_group.sftp.name
}

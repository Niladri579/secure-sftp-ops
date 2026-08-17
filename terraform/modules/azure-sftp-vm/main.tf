terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

resource "azurerm_resource_group" "sftp" {
  name     = "rg-sftp-${var.environment_name}"
  location = var.location
}

resource "azurerm_virtual_network" "sftp" {
  name                = "vnet-sftp-${var.environment_name}"
  address_space       = ["10.10.0.0/16"]
  location            = azurerm_resource_group.sftp.location
  resource_group_name = azurerm_resource_group.sftp.name
}

resource "azurerm_subnet" "sftp" {
  name                 = "snet-sftp"
  resource_group_name  = azurerm_resource_group.sftp.name
  virtual_network_name = azurerm_virtual_network.sftp.name
  address_prefixes     = ["10.10.1.0/24"]
}

resource "azurerm_network_security_group" "sftp" {
  name                = "nsg-sftp-${var.environment_name}"
  location            = azurerm_resource_group.sftp.location
  resource_group_name = azurerm_resource_group.sftp.name

  # Deliberately no default inbound rule for port 22/2222.
  # Rules are added exclusively via sftp-whitelist-ip.yml so the
  # allow-list stays fully auditable through GitHub Actions runs.
}

resource "azurerm_public_ip" "sftp" {
  name                = "pip-sftp-${var.environment_name}"
  location            = azurerm_resource_group.sftp.location
  resource_group_name = azurerm_resource_group.sftp.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "sftp" {
  name                = "nic-sftp-${var.environment_name}"
  location            = azurerm_resource_group.sftp.location
  resource_group_name = azurerm_resource_group.sftp.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.sftp.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.sftp.id
  }
}

resource "azurerm_network_interface_security_group_association" "sftp" {
  network_interface_id     = azurerm_network_interface.sftp.id
  network_security_group_id = azurerm_network_security_group.sftp.id
}

resource "azurerm_linux_virtual_machine" "sftp" {
  name                = "vm-sftp-${var.environment_name}"
  resource_group_name = azurerm_resource_group.sftp.name
  location            = azurerm_resource_group.sftp.location
  size                = var.vm_size
  admin_username      = "sftpadmin"

  network_interface_ids = [azurerm_network_interface.sftp.id]

  admin_ssh_key {
    username   = "sftpadmin"
    public_key = var.admin_ssh_pubkey
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  # sshd_config, chroot layout, and user schema are applied via the
  # shared common-sftp-config module templates at boot (custom_data),
  # not duplicated here.
  custom_data = base64encode(templatefile(
    "${path.module}/../common-sftp-config/templates/cloud-init.tpl",
    { chroot_root = "/data/sftp" }
  ))
}

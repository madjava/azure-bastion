# Spokes Virtual Machines

# Spoke 1 - Ubuntu VM
# resource "azurerm_public_ip" "spoke1_pip" {
#   name                = "spoke1-ubuntu-pip"
#   location            = azurerm_resource_group.rg.location
#   resource_group_name = azurerm_resource_group.rg.name
#   allocation_method   = "Static"
#   tags                = local.tags

#   lifecycle {
#     create_before_destroy = true
#   }
# }

resource "azurerm_network_interface" "spoke1_nic" {
  name                = "spoke1-ubuntu-nic"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags
  # accelerated_networking_enabled = true # Uncomment if supported by VM SKU

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.spoke1_subnet.id
    private_ip_address_allocation = "Dynamic"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_linux_virtual_machine" "ubuntu_vm" {
  name                = "spoke1-ubuntu-vm"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = var.vm_sku_b2s
  admin_username      = "azureuser"
  tags                = local.tags

  network_interface_ids = [azurerm_network_interface.spoke1_nic.id]

  admin_ssh_key {
    username   = "azureuser"
    public_key = tls_private_key.this.public_key_openssh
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

  # Enable Azure AD authentication
  identity {
    type = "SystemAssigned"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Install AAD SSH Login extension for Linux VM
resource "azurerm_virtual_machine_extension" "aad_ssh_login" {
  name                 = "AADSSHLoginForLinux"
  virtual_machine_id   = azurerm_linux_virtual_machine.ubuntu_vm.id
  publisher            = "Microsoft.Azure.ActiveDirectory"
  type                 = "AADSSHLoginForLinux"
  type_handler_version = "1.0"

  settings = jsonencode({
    "EnableAADLogin" = true
  })

  tags = merge(local.tags, {
    Purpose = "aad-ssh-login"
  })

  depends_on = [azurerm_linux_virtual_machine.ubuntu_vm]
}

# Spoke 2 - Windows VM
# resource "azurerm_public_ip" "spoke2_pip" {
#   name                = "spoke2-windows-pip"
#   location            = azurerm_resource_group.rg.location
#   resource_group_name = azurerm_resource_group.rg.name
#   allocation_method   = "Static"
#   tags                = local.tags

#   lifecycle {
#     create_before_destroy = true
#   }
# }

resource "azurerm_network_interface" "spoke2_nic" {
  name                = "spoke2-windows-nic"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  # accelerated_networking_enabled = true
  tags = local.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.spoke2_subnet.id
    private_ip_address_allocation = "Dynamic"
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_windows_virtual_machine" "windows_vm" {
  name                = "spoke2-win-vm"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = var.vm_sku_b2s

  admin_username = "azureuser"
  admin_password = azurerm_key_vault_secret.windows_admin_password.value
  tags           = local.tags

  network_interface_ids = [azurerm_network_interface.spoke2_nic.id]

  # Enable Azure AD authentication
  identity {
    type = "SystemAssigned"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-Datacenter"
    version   = "latest"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Install AAD Login extension for Windows VM
resource "azurerm_virtual_machine_extension" "aad_login_windows" {
  name                 = "AADLoginForWindows"
  virtual_machine_id   = azurerm_windows_virtual_machine.windows_vm.id
  publisher            = "Microsoft.Azure.ActiveDirectory"
  type                 = "AADLoginForWindows"
  type_handler_version = "1.0"

  settings = jsonencode({})

  tags = merge(local.tags, {
    Purpose = "aad-login-windows"
  })

  depends_on = [azurerm_windows_virtual_machine.windows_vm]
}

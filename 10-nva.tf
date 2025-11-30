resource "azurerm_network_interface" "nva_nic" {
  for_each              = toset(local.nva_vm)
  name                  = "nva-nic"
  location              = azurerm_resource_group.rg.location
  resource_group_name   = azurerm_resource_group.rg.name
  ip_forwarding_enabled = true
  # accelerated_networking_enabled = true # Uncomment if supported by VM SKU
  tags = local.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.nva_subnet.id
    private_ip_address_allocation = "Dynamic"
  }
  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_linux_virtual_machine" "nva" {
  for_each            = toset(local.nva_vm)
  name                = "nva-vm"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  admin_username      = "azureuser"
  size                = var.vm_sku
  tags                = local.tags

  network_interface_ids = [
    azurerm_network_interface.nva_nic[each.key].id,
  ]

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

  custom_data = base64encode(file("${path.module}/nva-init.sh"))

  lifecycle {
    create_before_destroy = true
  }
}

# Route Table for Spoke Subnets - Routes traffic through NVA
resource "azurerm_route_table" "rt_spoke" {
  for_each                      = toset(local.nva_vm)
  name                          = "rt-spoke-via-nva"
  location                      = azurerm_resource_group.rg.location
  resource_group_name           = azurerm_resource_group.rg.name
  bgp_route_propagation_enabled = false # Disable BGP route propagation to force traffic through NVA
  tags = merge(local.tags, {
    Purpose          = "spoke-subnet-routing"
    RouteDestination = "nva"
  })

  # Default route through NVA
  route {
    name                   = "default-via-nva"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = azurerm_network_interface.nva_nic[each.key].private_ip_address
  }

  depends_on = [
    azurerm_network_interface.nva_nic,
    azurerm_linux_virtual_machine.nva
  ]

  lifecycle {
    create_before_destroy = true
  }
}

# Associate Route Table with Spoke 1 Subnet
resource "azurerm_subnet_route_table_association" "spoke1_rt_assoc" {
  for_each       = toset(local.nva_vm)
  subnet_id      = azurerm_subnet.spoke1_subnet.id
  route_table_id = azurerm_route_table.rt_spoke[each.key].id

  depends_on = [
    azurerm_route_table.rt_spoke,
    azurerm_subnet.spoke1_subnet
  ]

  lifecycle {
    create_before_destroy = true
  }
}

# Associate Route Table with Spoke 2 Subnet
resource "azurerm_subnet_route_table_association" "spoke2_rt_assoc" {
  for_each       = toset(local.nva_vm)
  subnet_id      = azurerm_subnet.spoke2_subnet.id
  route_table_id = azurerm_route_table.rt_spoke[each.key].id

  depends_on = [
    azurerm_route_table.rt_spoke,
    azurerm_subnet.spoke2_subnet
  ]

  lifecycle {
    create_before_destroy = true
  }
}

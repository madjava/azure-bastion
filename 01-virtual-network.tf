resource "azurerm_virtual_network" "hub_vnet" {
  name                = var.vnet_name
  address_space       = var.vnet_address_space
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_subnet" "bastion_subnet" {
  name                 = var.bastion_subnet_name
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.hub_vnet.name
  address_prefixes     = var.bastion_subnet_address_prefixes

  lifecycle {
    create_before_destroy = true
  }
}

# create a subnet call nva subnet using address space of 10.1.1.0/24
resource "azurerm_subnet" "nva_subnet" {
  name                 = "nva"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.hub_vnet.name
  address_prefixes     = var.nva_subnet_address_prefixes

  lifecycle {
    create_before_destroy = true
  }
}

# Spoke VNet 1 (Ubuntu VM)
resource "azurerm_virtual_network" "spoke1" {
  name                = "spoke1-vnet"
  address_space       = var.spoke1_address_space
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_subnet" "spoke1_subnet" {
  name                 = "default"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.spoke1.name
  address_prefixes     = var.spoke1_default_subnet_address_prefixes

  lifecycle {
    create_before_destroy = true
  }
}

# NSG for Spoke 1
resource "azurerm_network_security_group" "spoke1_nsg" {
  name                = "spoke1-nsg"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  security_rule = []
  tags          = local.tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_subnet_network_security_group_association" "spoke1_nsg_assoc" {
  subnet_id                 = azurerm_subnet.spoke1_subnet.id
  network_security_group_id = azurerm_network_security_group.spoke1_nsg.id

  lifecycle {
    create_before_destroy = true
  }
}

# VNet Peering: Hub <-> Spoke1
resource "azurerm_virtual_network_peering" "hub_to_spoke1" {
  name                         = "hub-to-spoke1"
  resource_group_name          = azurerm_resource_group.rg.name
  virtual_network_name         = azurerm_virtual_network.hub_vnet.name
  remote_virtual_network_id    = azurerm_virtual_network.spoke1.id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_virtual_network_peering" "spoke1_to_hub" {
  name                         = "spoke1-to-hub"
  resource_group_name          = azurerm_resource_group.rg.name
  virtual_network_name         = azurerm_virtual_network.spoke1.name
  remote_virtual_network_id    = azurerm_virtual_network.hub_vnet.id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true

  lifecycle {
    create_before_destroy = true
  }
}

# Spoke VNet 2 (Windows VM)
resource "azurerm_virtual_network" "spoke2" {
  name                = "spoke2-vnet"
  address_space       = var.spoke2_address_space
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_subnet" "spoke2_subnet" {
  name                 = "default"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.spoke2.name
  address_prefixes     = var.spoke2_default_subnet_address_prefixes

  lifecycle {
    create_before_destroy = true
  }
}

# NSG for Spoke 2
resource "azurerm_network_security_group" "spoke2_nsg" {
  name                = "spoke2-nsg"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  security_rule = []
  tags          = local.tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_subnet_network_security_group_association" "spoke2_nsg_assoc" {
  subnet_id                 = azurerm_subnet.spoke2_subnet.id
  network_security_group_id = azurerm_network_security_group.spoke2_nsg.id

  lifecycle {
    create_before_destroy = true
  }
}

# VNet Peering: Hub <-> Spoke2
resource "azurerm_virtual_network_peering" "hub_to_spoke2" {
  name                         = "hub-to-spoke2"
  resource_group_name          = azurerm_resource_group.rg.name
  virtual_network_name         = azurerm_virtual_network.hub_vnet.name
  remote_virtual_network_id    = azurerm_virtual_network.spoke2.id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_virtual_network_peering" "spoke2_to_hub" {
  name                         = "spoke2-to-hub"
  resource_group_name          = azurerm_resource_group.rg.name
  virtual_network_name         = azurerm_virtual_network.spoke2.name
  remote_virtual_network_id    = azurerm_virtual_network.hub_vnet.id
  allow_forwarded_traffic      = true
  allow_virtual_network_access = true

  lifecycle {
    create_before_destroy = true
  }
}

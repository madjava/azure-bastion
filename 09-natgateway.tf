# create a NAT gateway in the nva subnet
resource "azurerm_nat_gateway" "nat_gateway" {
  for_each                = toset(local.nat_gateway)
  name                    = var.nat_gateway_name
  location                = azurerm_resource_group.rg.location
  resource_group_name     = azurerm_resource_group.rg.name
  sku_name                = "Standard"
  idle_timeout_in_minutes = 4
  tags                    = local.tags

  lifecycle {
    create_before_destroy = true
  }
}

# create a public ip for the nat gateway
resource "azurerm_public_ip" "nat_gateway_ip" {
  for_each            = toset(local.nat_gateway)
  name                = "nat-gateway-pip"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.tags

  lifecycle {
    create_before_destroy = true
  }
}

# associate the public ip with the nat gateway
resource "azurerm_nat_gateway_public_ip_association" "nat_gateway_ip_association" {
  for_each             = toset(local.nat_gateway)
  nat_gateway_id       = azurerm_nat_gateway.nat_gateway[each.key].id
  public_ip_address_id = azurerm_public_ip.nat_gateway_ip[each.key].id

  lifecycle {
    create_before_destroy = true
  }
}

# associate the nat gateway with the nva subnet
resource "azurerm_subnet_nat_gateway_association" "nva_subnet_nat_gateway_association" {
  for_each       = toset(local.nat_gateway)
  nat_gateway_id = azurerm_nat_gateway.nat_gateway[each.key].id
  subnet_id      = azurerm_subnet.nva_subnet.id

  lifecycle {
    create_before_destroy = true
  }
}
# Private DNS Zone
resource "azurerm_private_dns_zone" "bastion_dns" {
  for_each            = toset(local.private_bastion)
  name                = "privatelink.bastion.azure.com"
  resource_group_name = azurerm_resource_group.rg.name

  lifecycle {
    create_before_destroy = true
  }
}

# Link DNS Zone to VNet
resource "azurerm_private_dns_zone_virtual_network_link" "bastion_dns_link" {
  for_each              = toset(local.private_bastion)
  name                  = "bastion-dns-link"
  resource_group_name   = azurerm_resource_group.rg.name
  private_dns_zone_name = azurerm_private_dns_zone.bastion_dns[each.key].name
  virtual_network_id    = azurerm_virtual_network.hub_vnet.id

  lifecycle {
    create_before_destroy = true
  }
}

# Private Endpoint
resource "azurerm_private_endpoint" "bastion_private_endpoint" {
  for_each            = toset(local.private_bastion)
  name                = "pe-bastion"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  subnet_id           = azurerm_subnet.bastion_subnet.id # Or use a different subnet

  private_service_connection {
    name                           = "bastion-private-connection"
    private_connection_resource_id = azurerm_bastion_host.bastion.id
    is_manual_connection           = false
    subresource_names              = ["bastionHost"]
  }

  private_dns_zone_group {
    name                 = "bastion-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.bastion_dns[each.key].id]
  }

  lifecycle {
    create_before_destroy = true
  }
}

# output "bastion_id" {
#   value = azurerm_bastion_host.bastion.id
# }
# output "bastion_connect_group_id" {
#   value = azuread_group.bastion_connect.object_id
# }
# output "bastion_upload_download_group_id" {
#   value = azuread_group.bastion_upload_download.object_id
# }
# output "bastion_upload_only_group_id" {
#   value = azuread_group.bastion_upload_only.object_id
# }

# # output "root_cert_base64" {
# #   value = base64encode(tls_self_signed_cert.root_cert.cert_pem)
# # }

# # VPN Gateway Public IP Output
# output "vpn_gateway_public_ip" {
#   description = "VPN Gateway public IP address for client configuration"
#   value       = var.use_vpn_gateway ? azurerm_public_ip.vpn_pip["vpn"].ip_address : null
# }

# # VPN Root Certificate Output
# output "vpn_root_certificate" {
#   description = "Root certificate for P2S VPN client configuration (PEM format)"
#   value       = var.use_vpn_gateway ? tls_self_signed_cert.root_cert["vpn"].cert_pem : null
#   sensitive   = true
# }

# # VPN Root Certificate (Base64 for Azure)
# output "vpn_root_certificate_data" {
#   description = "Root certificate data for Azure VPN Gateway configuration"
#   value = var.use_vpn_gateway ? replace(
#     replace(
#       replace(tls_self_signed_cert.root_cert["vpn"].cert_pem, "-----BEGIN CERTIFICATE-----", ""),
#       "-----END CERTIFICATE-----", ""
#     ),
#     "\n", ""
#   ) : null
#   sensitive = true
# }

# # VPN Client Configuration Instructions
# output "vpn_client_setup_instructions" {
#   description = "Instructions for setting up VPN client"
#   value = var.use_vpn_gateway ? {
#     gateway_url          = "https://${azurerm_public_ip.vpn_pip["vpn"].ip_address}"
#     client_address_pool  = var.p2s_client_address_pool
#     download_vpn_client  = "Download VPN client from Azure Portal > Virtual Network Gateway > Point-to-site configuration"
#     certificate_required = "Install the root certificate in your client's Trusted Root Certificate Authorities store"
#   } : null
# }

# # Bastion Host Output
# output "bastion_fqdn" {
#   description = "Bastion host FQDN for connecting to VMs"
#   value       = !var.bastion_is_private ? azurerm_bastion_host.bastion.dns_name : null
# }

# # Resource Group Information
# output "resource_group_name" {
#   description = "Name of the created resource group"
#   value       = azurerm_resource_group.rg.name
# }

# output "resource_group_location" {
#   description = "Location of the created resource group"
#   value       = azurerm_resource_group.rg.location
# }

# # Virtual Network Information
# output "vnet_id" {
#   description = "ID of the management virtual network"
#   value       = azurerm_virtual_network.hub_vnet.id
# }

# output "vnet_address_space" {
#   description = "Address space of the management virtual network"
#   value       = azurerm_virtual_network.hub_vnet.address_space
# }

# # Key Vault Information
# output "key_vault_uri" {
#   description = "URI of the Key Vault for certificate and secret storage"
#   value       = azurerm_key_vault.kv.vault_uri
#   sensitive   = true
# }

# # Log Analytics Workspace
# output "log_analytics_workspace_id" {
#   description = "Log Analytics Workspace ID for monitoring"
#   value       = azurerm_log_analytics_workspace.law.id
# }

# # Output NVA Private IP for reference
# output "nva_private_ip" {
#   description = "Private IP address of the NVA VM used for routing"
#   value       = azurerm_network_interface.nva_nic.private_ip_address
# }

# # Output Route Table ID for reference
# output "spoke_route_table_id" {
#   description = "Route table ID for spoke subnets routing through NVA"
#   value       = azurerm_route_table.rt_spoke.id
# }
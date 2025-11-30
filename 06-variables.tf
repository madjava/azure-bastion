variable "subscription_id" {
  description = "Azure subscription ID"
}

variable "resource_group_name" {
  description = "Resource group name"
}

variable "location" {
  description = "Azure region"
  default     = "uksouth"
}

variable "vnet_name" {
  description = "Hub VNet name"
  default     = "hub-vnet"
}

variable "vnet_address_space" {
  description = "Hub VNet address space"
  default     = ["10.1.0.0/20"]
}

variable "bastion_subnet_address_prefixes" {
  description = "Address prefixes for the Bastion subnet"
  type        = list(string)
  default     = ["10.1.15.0/24"]
}

variable "nva_subnet_address_prefixes" {
  description = "Address prefixes for the NVA subnet"
  type        = list(string)
  default     = ["10.1.1.0/24"]
}

variable "spoke1_address_space" {
  description = "Spoke 1 VNet address space"
  type        = list(string)
  default     = ["10.2.0.0/24"]
}

variable "spoke1_default_subnet_address_prefixes" {
  description = "Address prefixes for Spoke 1 default subnet"
  type        = list(string)
  default     = ["10.2.0.0/24"]
}

variable "spoke2_address_space" {
  description = "Spoke 2 VNet address space"
  type        = list(string)
  default     = ["10.3.0.0/24"]
}

variable "spoke2_default_subnet_address_prefixes" {
  description = "Address prefixes for Spoke 2 default subnet"
  type        = list(string)
  default     = ["10.3.0.0/24"]
}

variable "bastion_is_private" {
  description = "Whether the Bastion host is private"
  type        = bool
  default     = false
}

variable "bastion_name" {
  description = "Azure Bastion name"
  default     = "bastion-svc"
}

variable "bastion_sku" {
  description = "Azure Bastion SKU"
  default     = "Premium"
}

variable "bastion_tunneling_enabled" {
  description = "Enable tunneling for Bastion host"
  type        = bool
  default     = true
}

variable "bastion_shareable_link_enabled" {
  description = "Enable shareable link for Bastion host"
  type        = bool
  default     = true
}

variable "bastion_file_copy_enabled" {
  description = "Enable file copy for Bastion host"
  type        = bool
  default     = true
}

variable "bastion_session_recording_enabled" {
  description = "Enable session recording for Bastion host"
  type        = bool
  default     = false
}

variable "bastion_scale_units" {
  description = "Number of scale units for the Bastion host"
  type        = number
  default     = 2
}

variable "bastion_zones" {
  description = "Availability zones for the Bastion host"
  type        = list(number)
  default     = [1, 2, 3]
}

variable "bastion_ip_connect_enabled" {
  description = "Allow connecting directly to target VMs using their private IP addresses through the Bastion service"
  type        = bool
  default     = true
}

variable "storage_account_name" {
  description = "Storage account name"
  default     = "bastion"
}

variable "bastion_log_delete_after_days" {
  description = "Number of days after which Bastion logs are deleted"
  type        = number
  default     = 2
}

variable "law_retention_in_days" {
  description = "Log Analytics Workspace retention in days"
  type        = number
  default     = 6
}

variable "bastion_subnet_name" {
  description = "Bastion subnet name"
  default     = "AzureBastionSubnet"
}

variable "vpn_gateway_name" {
  description = "VPN Gateway name"
  default     = "vpn-gateway-hub"
}

variable "vpn_gateway_sku" {
  description = "VPN Gateway SKU"
  default     = "VpnGw1"
}

variable "vpn_gateway_type" {
  description = "VPN Gateway type"
  default     = "Vpn"
}

variable "vpn_route_type" {
  description = "VPN Gateway route type"
  default     = "RouteBased"
}

variable "vpn_address_prefixes" {
  description = "VPN Gateway address prefixes"
  type        = list(string)
  default     = ["10.1.14.0/24"]
}

variable "use_vpn_gateway" {
  description = "Whether to deploy a VPN Gateway"
  type        = bool
  default     = false
}

variable "p2s_client_address_pool" {
  description = "Point-to-Site VPN client address pool"
}

variable "nat_gateway_name" {
  description = "NAT Gateway name"
  default     = "nat-gateway-hub"
}

variable "use_nat_gateway" {
  description = "Whether to deploy a NAT Gateway"
  type        = bool
  default     = false
}

variable "expiresAfter" {
  description = "Tag to indicate when resource expires, e.g., '30d' for 30 days."
  type        = string
  default     = "2025-11-30"
}

variable "builtFrom" {
  description = "Tag to indicate where the resource was built from."
  type        = string
  default     = "localdev"
}

variable "product" {
  description = "Tag to indicate the product for the resource."
  type        = string
  default     = "hub"
}

variable "environment" {
  description = "The environment for the Azure resources."
  type        = string
  default     = "sbox"
}


variable "windows_admin_password_secret_name" {
  description = "Name of the Key Vault secret containing Windows admin password"
  type        = string
  default     = "windows-admin-password"
}

variable "vm_sku" {
  description = "SKU for the virtual machines"
  type        = string
  default     = "Standard_B1s"
}

variable "use_nva_vm" {
  description = "Whether to deploy a Network Virtual Appliance (NVA) VM"
  type        = bool
  default     = false
}

variable "vm_sku_d2s_v5" {
  description = "SKU for the D2s v5 virtual machines"
  type        = string
  default     = "Standard_D2s_v5"
}

variable "vm_sku_b2s" {
  description = "SKU for the B2s virtual machines"
  type        = string
  default     = "Standard_B2s"
}

locals {
  premium_bastion = var.bastion_sku == "Premium" ? true : false
  private_bastion = var.bastion_is_private ? ["bastion"] : []
  vpn_gateway     = var.use_vpn_gateway ? ["vpn"] : []
  nat_gateway     = var.use_nat_gateway ? ["nat"] : []
  nva_vm          = var.use_nva_vm ? ["nva"] : []
  tags = {
    expiresAfter = var.expiresAfter
    builtFrom    = var.builtFrom
    product      = var.product
    environment  = var.environment
  }
}

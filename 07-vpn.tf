# Only create VNP resources if use_vpn_gateway is true

# Azure VPN Gateway with Point-to-Site (P2S) Configuration
resource "azurerm_subnet" "gateway_subnet" {
  for_each             = toset(local.vpn_gateway)
  name                 = "GatewaySubnet"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.hub_vnet.name
  address_prefixes     = var.vpn_address_prefixes
}

# Public IP for VPN Gateway
resource "azurerm_public_ip" "vpn_pip" {
  for_each            = toset(local.vpn_gateway)
  name                = "${var.vpn_gateway_name}-pip"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Dynamic"
  sku                 = "Standard"
  tags                = local.tags

  lifecycle {
    create_before_destroy = true
  }
}

# Generate Self-Signed Certificate for P2S VPN
resource "tls_private_key" "root_key" {
  for_each  = toset(local.vpn_gateway)
  algorithm = "RSA"
  rsa_bits  = 2048

  lifecycle {
    create_before_destroy = true
  }
}

resource "tls_self_signed_cert" "root_cert" {
  for_each        = toset(local.vpn_gateway)
  private_key_pem = tls_private_key.root_key[each.key].private_key_pem

  subject {
    common_name  = "P2SRootCert"
    organization = "PartedWaves"
  }

  validity_period_hours = 8760 # 1 year
  allowed_uses = [
    "key_encipherment",
    "digital_signature",
    "cert_signing",
    "crl_signing"
  ]
  is_ca_certificate = true

  lifecycle {
    create_before_destroy = true
  }
}

# Store certificate in Key Vault for secure management
resource "azurerm_key_vault_certificate" "vpn_root_cert" {
  for_each     = toset(local.vpn_gateway)
  name         = "vpn-p2s-root-cert"
  key_vault_id = azurerm_key_vault.kv.id

  certificate {
    contents = base64encode(tls_self_signed_cert.root_cert[each.key].cert_pem)
  }

  certificate_policy {
    issuer_parameters {
      name = "Self"
    }

    key_properties {
      exportable = true
      key_size   = 2048
      key_type   = "RSA"
      reuse_key  = false
    }

    secret_properties {
      content_type = "application/x-pkcs12"
    }
  }

  tags = local.tags

  depends_on = [
    azurerm_key_vault.kv,
    tls_self_signed_cert.root_cert
  ]

  lifecycle {
    create_before_destroy = true
  }
}

# VPN Gateway with P2S configuration
resource "azurerm_virtual_network_gateway" "vpn_gateway" {
  # deploy vnp gateway only if use_vpn_gateway is true, dont use count
  for_each            = toset(local.vpn_gateway)
  name                = var.vpn_gateway_name
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  type     = var.vpn_gateway_type
  vpn_type = var.vpn_route_type
  sku      = var.vpn_gateway_sku
  tags     = local.tags

  ip_configuration {
    name                          = "vpngateway-ipconfig"
    public_ip_address_id          = azurerm_public_ip.vpn_pip[each.key].id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = azurerm_subnet.gateway_subnet[each.key].id
  }

  enable_bgp = false

  vpn_client_configuration {
    address_space = [var.p2s_client_address_pool] # P2S client address pool

    vpn_auth_types = ["Certificate"]

    root_certificate {
      name = "P2SRootCert"
      # Extract only the certificate content without headers
      public_cert_data = replace(
        replace(
          replace(tls_self_signed_cert.root_cert[each.key].cert_pem, "-----BEGIN CERTIFICATE-----", ""),
          "-----END CERTIFICATE-----", ""
        ),
        "\n", ""
      )
    }
  }

  # Add routing configuration for better P2S connectivity
  custom_route {
    address_prefixes = ["192.168.0.0/16", "172.16.0.0/12"]
  }

  # Enable point-to-site routing
  depends_on = [
    azurerm_subnet.gateway_subnet,
    azurerm_public_ip.vpn_pip,
    tls_self_signed_cert.root_cert
  ]

  lifecycle {
    create_before_destroy = true
  }
}

# Create an SSH key
resource "tls_private_key" "this" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Create an Azure Key Vault to store the certificate and secrets
resource "azurerm_key_vault" "kv" {
  name                        = "kv-${azurerm_resource_group.rg.name}"
  resource_group_name         = azurerm_resource_group.rg.name
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  location                    = azurerm_resource_group.rg.location
  sku_name                    = "standard"
  purge_protection_enabled    = true
  enabled_for_disk_encryption = true

  # Configure access policy for current service principal
  access_policy {
    tenant_id = data.azurerm_client_config.current.tenant_id
    object_id = data.azurerm_client_config.current.object_id

    key_permissions = [
      "Get", "List", "Update", "Create", "Import", "Delete",
      "Recover", "Backup", "Restore", "Decrypt", "Encrypt",
      "Sign", "Verify", "WrapKey", "UnwrapKey"
    ]

    secret_permissions = [
      "Get", "List", "Set", "Delete", "Recover",
      "Backup", "Restore", "Purge"
    ]

    certificate_permissions = [
      "Get", "List", "Update", "Create", "Import", "Delete",
      "Recover", "Backup", "Restore", "ManageContacts",
      "ManageIssuers", "GetIssuers", "ListIssuers", "SetIssuers", "DeleteIssuers"
    ]
  }

  tags = merge(local.tags, {
    Purpose = "key-vault"
  })

  depends_on = [
    tls_private_key.this
  ]
}
# resource "azurerm_key_vault" "kv" {
#   name                = "kv-${azurerm_resource_group.rg.name}"
#   resource_group_name = azurerm_resource_group.rg.name
#   tenant_id           = data.azurerm_client_config.current.tenant_id
#   location            = azurerm_resource_group.rg.location
#   sku_name            = "standard"
#   purge_protection_enabled    = true
#   enabled_for_disk_encryption = true

#   # Enable RBAC for Key Vault
#   enable_rbac_authorization = true

#   tags = merge(local.tags, {
#     Purpose = "key-vault"
#   })

#   depends_on = [
#     tls_private_key.this
#   ]
# }

# Store the root certificate in Key Vault
resource "azurerm_key_vault_certificate" "root_cert_kv" {
  name         = "P2SRootCert"
  key_vault_id = azurerm_key_vault.kv.id
  tags         = local.tags

  certificate_policy {
    issuer_parameters {
      name = "Self"
    }

    key_properties {
      exportable = true
      key_type   = "RSA"
      key_size   = 2048
      reuse_key  = true
    }

    secret_properties {
      content_type = "application/x-pem-file"
    }

    x509_certificate_properties {
      subject            = "CN=P2SRootCert"
      validity_in_months = 12
      key_usage          = ["digitalSignature", "keyEncipherment", "keyCertSign"]
    }
  }

}

# Assign Key Vault Secrets Officer role to the current user/service principal
resource "azurerm_role_assignment" "kv_secrets_officer" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id

  # Add a delay to ensure the role assignment is propagated
  depends_on = [azurerm_key_vault.kv]
}

# Add a time delay to ensure RBAC propagation
resource "time_sleep" "rbac_propagation" {
  depends_on      = [azurerm_role_assignment.kv_secrets_officer]
  create_duration = "30s"
}

# Store the SSH private key in Key Vault as a secret
resource "azurerm_key_vault_secret" "ssh-key" {
  name         = "vm-ssh-key"
  value        = tls_private_key.this.private_key_pem
  key_vault_id = azurerm_key_vault.kv.id

  tags = merge(local.tags, {
    Purpose = "vm-ssh-key"
  })

  depends_on = [
    time_sleep.rbac_propagation,
    tls_private_key.this
  ]
}

# Store the SSH private key in Key Vault as a secret
resource "azurerm_key_vault_secret" "windows_admin_password" {
  name         = var.windows_admin_password_secret_name
  value        = random_password.password.result
  key_vault_id = azurerm_key_vault.kv.id

  tags = merge(local.tags, {
    Purpose = "vm-windows-admin-password"
  })

  depends_on = [
    time_sleep.rbac_propagation
  ]
}

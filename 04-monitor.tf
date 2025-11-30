resource "azurerm_log_analytics_workspace" "law" {
  name                = "${var.bastion_name}-law"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "PerGB2018"
  retention_in_days   = var.law_retention_in_days
  tags                = local.tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_monitor_diagnostic_setting" "bastion_diag" {
  name                       = "bastion-svc-diagnostics"
  target_resource_id         = azurerm_bastion_host.bastion.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id

  # Correct log categories for Azure Bastion
  enabled_log {
    category = "BastionAuditLogs"
  }

  # Optional: Add metrics if needed
  metric {
    category = "AllMetrics"
    enabled  = true

    retention_policy {
      enabled = false
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_storage_account" "session_storage" {
  name                       = "sa${var.storage_account_name}${random_string.storage_suffix.result}"
  resource_group_name        = azurerm_resource_group.rg.name
  location                   = azurerm_resource_group.rg.location
  account_tier               = "Standard"
  account_replication_type   = "LRS"
  https_traffic_only_enabled = true
  min_tls_version            = "TLS1_2"
  tags                       = local.tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_storage_management_policy" "session_retention" {
  storage_account_id = azurerm_storage_account.session_storage.id

  rule {
    name    = "delete-old-blobs"
    enabled = true

    filters {
      blob_types = ["blockBlob"]
    }

    actions {
      base_blob {
        delete_after_days_since_modification_greater_than = var.bastion_log_delete_after_days
      }
    }
  }
}

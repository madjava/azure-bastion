resource "azuread_group" "bastion_connect" {
  display_name     = "Bastion-Connect"
  security_enabled = true

  lifecycle {
    create_before_destroy = true
  }
}

resource "azuread_group" "bastion_upload_download" {
  display_name     = "Bastion-UploadDownload"
  security_enabled = true

  lifecycle {
    create_before_destroy = true
  }
}

resource "azuread_group" "bastion_upload_only" {
  display_name     = "Bastion-UploadOnly"
  security_enabled = true

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_role_assignment" "connect_reader" {
  scope                = azurerm_bastion_host.bastion.id
  role_definition_name = "Reader"
  principal_id         = azuread_group.bastion_connect.object_id

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_role_assignment" "connect_vm_login" {
  scope                = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}"
  role_definition_name = "Virtual Machine User Login"
  principal_id         = azuread_group.bastion_connect.object_id

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_role_assignment" "upload_download_vm_contributor" {
  scope                = "/subscriptions/${var.subscription_id}/resourceGroups/${var.resource_group_name}"
  role_definition_name = "Virtual Machine Contributor"
  principal_id         = azuread_group.bastion_upload_download.object_id

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_role_assignment" "upload_download_assignment" {
  scope                = azurerm_bastion_host.bastion.id
  role_definition_name = "Reader"
  principal_id         = azuread_group.bastion_upload_download.object_id

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_role_assignment" "upload_only_assignment" {
  scope                = azurerm_bastion_host.bastion.id
  role_definition_name = "Reader"
  principal_id         = azuread_group.bastion_upload_only.object_id

  lifecycle {
    create_before_destroy = true
  }
}

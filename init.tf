provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

provider "azuread" {}

provider "tls" {}


terraform {
  # In CI/CD, use remote backends e.g Azure Storage, HashiCorp Cloud etc.
  backend "local" {
    path = "terraform.tfstate"
  }
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.50"
    }
    random = {
      source  = "hashicorp/random"
      version = "3.7.2"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.13"
    }
  }
}

data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.tags
}

# Create a random password
resource "random_password" "password" {
  length           = 8
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

# Create a random string suffix for DNS names
resource "random_string" "suffix" {
  length  = 7
  upper   = false
  lower   = true
  numeric = true
  special = false
}

# Create a random string suffix for storage account names
resource "random_string" "storage_suffix" {
  length  = 5
  upper   = false
  lower   = true
  numeric = true
  special = false
}

# Configure desired versions of terraform, azurerm provider
terraform {
  required_providers {
    azurerm = {
      version = "4.38.1"
      source  = "hashicorp/azurerm"
    }
    random = {
      version = "~> 3.4"
      source  = "hashicorp/random"
    }
    archive = {
      version = "~> 2.4"
      source  = "hashicorp/archive"
    }
  }
}

provider "azurerm" {
  subscription_id = "98fc3001-5ba8-4215-acde-94ca7d64d2fa"
  storage_use_azuread = true
  features {
    key_vault {
      purge_soft_delete_on_destroy = false
    }
    
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
}

data "azurerm_client_config" "client" {}

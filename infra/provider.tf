# Configure desired versions of terraform, azurerm provider
terraform {
  required_providers {
    azurerm = {
      version = "4.29.0"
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
  subscription_id = "c7e7612d-69f5-47e2-9ddc-00e5096a1247"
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

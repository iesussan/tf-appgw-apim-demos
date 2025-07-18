# ---------------------------
# AZURE BYE FUNCTION APP MODULE
# Provides Function App with storage account and service plan
# ---------------------------

# Random string for unique names
resource "random_string" "unique" {
  length  = 8
  special = false
  upper   = false
}

# Storage Account for Function App
resource "azurerm_storage_account" "function_storage" {
  name                     = var.storage_account_name != "" ? var.storage_account_name : "stappgwbye${random_string.unique.result}"
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = var.storage_account_tier
  account_replication_type = var.storage_replication_type

  tags = var.tags
}

# Service Plan for Function App
resource "azurerm_service_plan" "function_plan" {
  name                = var.service_plan_name
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = var.os_type
  sku_name            = var.sku_name

  tags = var.tags
}

# Function App
resource "azurerm_linux_function_app" "function_app" {
  name                = var.function_app_name != "" ? var.function_app_name : "func-bye-function-${random_string.unique.result}"
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = azurerm_service_plan.function_plan.id
  storage_account_name       = azurerm_storage_account.function_storage.name
  storage_account_access_key = azurerm_storage_account.function_storage.primary_access_key

  site_config {
    application_stack {
      node_version = var.node_version
    }
    
    cors {
      allowed_origins = var.cors_allowed_origins
    }
  }

  app_settings = merge(
    {
      "FUNCTIONS_WORKER_RUNTIME" = var.functions_worker_runtime
      "WEBSITE_NODE_DEFAULT_VERSION" = var.website_node_default_version
      "FUNCTIONS_EXTENSION_VERSION" = var.functions_extension_version
    },
    var.additional_app_settings
  )

  # Provisioner for deployment (only if enabled)
  provisioner "local-exec" {
    command = <<-EOT
      if [ "${var.enable_auto_deploy}" = "true" ]; then
        echo "🚀 Desplegando código de Bye Function..."
        cd ${var.function_code_path}
        npm install
        echo "Esperando que la Function App esté lista..."
        sleep 30
        func azure functionapp publish ${self.name} --javascript
      else
        echo "Auto-deploy deshabilitado"
      fi
    EOT
    
    when = create
  }

  tags = var.tags
}

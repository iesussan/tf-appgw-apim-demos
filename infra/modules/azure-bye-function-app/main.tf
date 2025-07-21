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
      # Configuración crítica para deployment via zip package
      "WEBSITE_RUN_FROM_PACKAGE" = "1"
      "WEBSITE_MOUNT_ENABLED" = "1"
    },
    var.additional_app_settings
  )

  # Ignore changes to deployment-related settings to prevent terraform from breaking deployments
  lifecycle {
    ignore_changes = [
      app_settings["WEBSITE_RUN_FROM_PACKAGE"],
      app_settings["WEBSITE_MOUNT_ENABLED"],
      # Ignore authentication settings that Azure may modify
      ftp_publish_basic_authentication_enabled,
      webdeploy_publish_basic_authentication_enabled
    ]
  }

  # Provisioner for deployment (only if enabled)
  provisioner "local-exec" {
    command = <<-EOT
      if [ "${var.enable_auto_deploy}" = "true" ] && [ -f "${var.function_code_path}/deploy.sh" ]; then
        echo "🚀 Desplegando código de Bye Function usando deploy.sh..."
        cd ${var.function_code_path}
        chmod +x deploy.sh
        echo "Esperando que la Function App esté lista..."
        sleep 45
        ./deploy.sh ${self.name}
        echo "✅ Deployment completado para ${self.name}"
      elif [ "${var.enable_auto_deploy}" = "true" ]; then
        echo "🚀 Desplegando código de Bye Function usando func tools..."
        cd ${var.function_code_path}
        npm install
        echo "Esperando que la Function App esté lista..."
        sleep 30
        func azure functionapp publish ${self.name} --javascript
        echo "✅ Deployment completado para ${self.name}"
      else
        echo "Auto-deploy deshabilitado para ${self.name}"
      fi
    EOT
    
    when = create
  }

  tags = var.tags
}

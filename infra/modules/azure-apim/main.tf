# ---------------------------
# AZURE API MANAGEMENT MODULE
# Provides APIM instance with APIs and policies
# ---------------------------

# API Management Service
resource "azurerm_api_management" "apim" {
  name                = var.apim_name
  location            = var.location
  resource_group_name = var.resource_group_name
  publisher_name      = var.publisher_name
  publisher_email     = var.publisher_email
  sku_name            = var.sku_name

  tags = var.tags
}

# API for Function App (proxy inteligente)
resource "azurerm_api_management_api" "function_api" {
  name                = var.function_api_name
  resource_group_name = var.resource_group_name
  api_management_name = azurerm_api_management.apim.name
  revision            = var.api_revision
  display_name        = var.function_api_display_name
  path                = var.function_api_path
  protocols           = var.api_protocols
  description         = var.function_api_description
  subscription_required = var.subscription_required
  service_url = var.function_app_url
}

# Operations for different HTTP methods
resource "azurerm_api_management_api_operation" "function_proxy_get" {
  operation_id        = "function-proxy-get"
  api_name            = azurerm_api_management_api.function_api.name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = var.resource_group_name
  display_name        = "Function Proxy GET"
  method              = "GET"
  url_template        = var.function_proxy_url_template
  description         = var.function_proxy_description

  response {
    status_code = 200
    description = "Successful response"
    representation {
      content_type = "application/json"
    }
  }
}

resource "azurerm_api_management_api_operation" "function_proxy_post" {
  operation_id        = "function-proxy-post"
  api_name            = azurerm_api_management_api.function_api.name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = var.resource_group_name
  display_name        = "Function Proxy POST"
  method              = "POST"
  url_template        = var.function_proxy_url_template
  description         = var.function_proxy_description

  response {
    status_code = 200
    description = "Successful response"
    representation {
      content_type = "application/json"
    }
  }
}

resource "azurerm_api_management_api_operation" "function_proxy_put" {
  operation_id        = "function-proxy-put"
  api_name            = azurerm_api_management_api.function_api.name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = var.resource_group_name
  display_name        = "Function Proxy PUT"
  method              = "PUT"
  url_template        = var.function_proxy_url_template
  description         = var.function_proxy_description

  response {
    status_code = 200
    description = "Successful response"
    representation {
      content_type = "application/json"
    }
  }
}

resource "azurerm_api_management_api_operation" "function_proxy_delete" {
  operation_id        = "function-proxy-delete"
  api_name            = azurerm_api_management_api.function_api.name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = var.resource_group_name
  display_name        = "Function Proxy DELETE"
  method              = "DELETE"
  url_template        = var.function_proxy_url_template
  description         = var.function_proxy_description

  response {
    status_code = 200
    description = "Successful response"
    representation {
      content_type = "application/json"
    }
  }
}

# Policy for the Function proxy operations
# Policy única para la API de hello function
# Dependencias explícitas para evitar error 412 PreconditionFailed
resource "azurerm_api_management_api_policy" "hello_function_api_policy" {
  api_name            = azurerm_api_management_api.function_api.name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = var.resource_group_name
  xml_content         = var.hello_function_policy_xml_content

  # Esperar a que todas las operaciones estén completamente creadas
  depends_on = [
    azurerm_api_management_api_operation.function_proxy_get,
    azurerm_api_management_api_operation.function_proxy_post,
    azurerm_api_management_api_operation.function_proxy_put,
    azurerm_api_management_api_operation.function_proxy_delete,
    azurerm_api_management_api_operation.api_hello_shortcut
  ]
}

# Backend for the Function App
resource "azurerm_api_management_backend" "function_backend" {
  name                = var.function_backend_name
  resource_group_name = var.resource_group_name
  api_management_name = azurerm_api_management.apim.name
  protocol            = var.backend_protocol
  url                 = var.function_app_url
  description         = var.function_backend_description

  # APIM handles HTTPS for Azure Functions automatically
  tls {
    validate_certificate_chain = var.validate_certificate_chain
    validate_certificate_name  = var.validate_certificate_name
  }
}

# ---------------------------
# BYE FUNCTION API (Conditional creation)
# ---------------------------

# API for Bye Function App (proxy inteligente) - only if bye_function_app_url is provided
resource "azurerm_api_management_api" "bye_function_api" {
  count               = var.enable_bye_function ? 1 : 0
  name                = "bye-functions-api"
  resource_group_name = var.resource_group_name
  api_management_name = azurerm_api_management.apim.name
  revision            = "1"
  display_name        = "Bye Functions API"
  path                = "bye"
  protocols           = ["https"]
  description         = "Proxy para Bye Functions con reescritura automática"
  subscription_required = false
  service_url         = var.bye_function_app_url
}

# Operations for different HTTP methods - Bye Function
resource "azurerm_api_management_api_operation" "bye_function_proxy_get" {
  count               = var.enable_bye_function ? 1 : 0
  operation_id        = "bye-function-proxy-get"
  api_name            = azurerm_api_management_api.bye_function_api[0].name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = var.resource_group_name
  display_name        = "Bye Function Proxy GET"
  method              = "GET"
  url_template        = var.bye_function_proxy_url_template
  description         = "Proxy para GET de Bye Functions"

  response {
    status_code = 200
    description = "Successful response"
    representation {
      content_type = "application/json"
    }
  }
}

resource "azurerm_api_management_api_operation" "bye_function_proxy_post" {
  count               = var.enable_bye_function ? 1 : 0
  operation_id        = "bye-function-proxy-post"
  api_name            = azurerm_api_management_api.bye_function_api[0].name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = var.resource_group_name
  display_name        = "Bye Function Proxy POST"
  method              = "POST"
  url_template        = var.bye_function_proxy_url_template
  description         = "Proxy para POST de Bye Functions"

  response {
    status_code = 200
    description = "Successful response"
    representation {
      content_type = "application/json"
    }
  }
}

resource "azurerm_api_management_api_operation" "bye_function_proxy_put" {
  count               = var.enable_bye_function ? 1 : 0
  operation_id        = "bye-function-proxy-put"
  api_name            = azurerm_api_management_api.bye_function_api[0].name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = var.resource_group_name
  display_name        = "Bye Function Proxy PUT"
  method              = "PUT"
  url_template        = var.bye_function_proxy_url_template
  description         = "Proxy para PUT de Bye Functions"

  response {
    status_code = 200
    description = "Successful response"
    representation {
      content_type = "application/json"
    }
  }
}

resource "azurerm_api_management_api_operation" "bye_function_proxy_delete" {
  count               = var.enable_bye_function ? 1 : 0
  operation_id        = "bye-function-proxy-delete"
  api_name            = azurerm_api_management_api.bye_function_api[0].name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = var.resource_group_name
  display_name        = "Bye Function Proxy DELETE"
  method              = "DELETE"
  url_template        = var.bye_function_proxy_url_template
  description         = "Proxy para DELETE de Bye Functions"

  response {
    status_code = 200
    description = "Successful response"
    representation {
      content_type = "application/json"
    }
  }
}

# Policy for the Bye Function proxy operations
# Single API-level policy for bye function
# Dependencias explícitas para evitar error 412 PreconditionFailed
resource "azurerm_api_management_api_policy" "bye_function_api_policy" {
  count               = var.enable_bye_function ? 1 : 0
  api_name            = azurerm_api_management_api.bye_function_api[0].name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = var.resource_group_name
  xml_content         = var.bye_function_policy_xml_content

  # Esperar a que todas las operaciones estén completamente creadas
  depends_on = [
    azurerm_api_management_api_operation.bye_function_proxy_get,
    azurerm_api_management_api_operation.bye_function_proxy_post,
    azurerm_api_management_api_operation.bye_function_proxy_put,
    azurerm_api_management_api_operation.bye_function_proxy_delete,
    azurerm_api_management_api_operation.api_bye_shortcut
  ]
}

# Backend for the Bye Function App
resource "azurerm_api_management_backend" "bye_function_backend" {
  count               = var.enable_bye_function ? 1 : 0
  name                = "azure-bye-functions-backend"
  resource_group_name = var.resource_group_name
  api_management_name = azurerm_api_management.apim.name
  protocol            = "http"
  url                 = var.bye_function_app_url
  description         = "Backend para Bye Azure Functions"

  # APIM handles HTTPS for Azure Functions automatically
  tls {
    validate_certificate_chain = false
    validate_certificate_name  = false
  }
}

# ---------------------------
# NUEVAS OPERATIONS: API Shortcuts para Application Gateway
# Basado en la configuración exitosa implementada con az CLI
# ---------------------------

# Operation /api/hello en functions-api (shortcuts para AppGW)
resource "azurerm_api_management_api_operation" "api_hello_shortcut" {
  operation_id        = "api-hello"
  api_name            = azurerm_api_management_api.function_api.name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = var.resource_group_name
  display_name        = "API Hello Shortcut"
  method              = "GET"
  url_template        = "/api/hello"
  description         = "Shortcut endpoint para Application Gateway - redirige a hello-function"

  response {
    status_code = 200
    description = "Successful response from hello function"
    representation {
      content_type = "application/json"
    }
  }
}

# Operation /api/bye en bye-functions-api (shortcuts para AppGW)  
resource "azurerm_api_management_api_operation" "api_bye_shortcut" {
  count               = var.enable_bye_function ? 1 : 0
  operation_id        = "api-bye"
  api_name            = azurerm_api_management_api.bye_function_api[0].name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = var.resource_group_name
  display_name        = "API Bye Shortcut"
  method              = "GET"
  url_template        = "/api/bye"
  description         = "Shortcut endpoint para Application Gateway - redirige a bye-function"

  response {
    status_code = 200
    description = "Successful response from bye function"
    representation {
      content_type = "application/json"
    }
  }
}

# ---------------------------
# DIAGNOSTIC SETTINGS
# Envío de logs y métricas al Log Analytics workspace
# ---------------------------

resource "azurerm_monitor_diagnostic_setting" "apim_diagnostics" {
  count                          = var.enable_diagnostic_settings ? 1 : 0
  name                          = "${var.apim_name}-diagnostics"
  target_resource_id            = azurerm_api_management.apim.id
  log_analytics_workspace_id    = var.log_analytics_workspace_id

  # APIM Gateway Logs (los más importantes para correlacionar con AppGW)
  enabled_log {
    category = "GatewayLogs"
  }

  # APIM Developer Portal Audit Logs
  enabled_log {
    category = "DeveloperPortalAuditLogs"
  }

  # Todas las métricas de APIM
  metric {
    category = "AllMetrics"
    enabled  = true
  }

  lifecycle {
    ignore_changes = [
      log_analytics_workspace_id
    ]
  }
}

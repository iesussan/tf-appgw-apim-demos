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

# Wildcard operation to capture all routes
resource "azurerm_api_management_api_operation" "function_proxy" {
  operation_id        = var.function_proxy_operation_id
  api_name            = azurerm_api_management_api.function_api.name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = var.resource_group_name
  display_name        = var.function_proxy_display_name
  method              = var.function_proxy_method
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

# Policy for the Function proxy operation
resource "azurerm_api_management_api_operation_policy" "function_proxy_policy" {
  api_name            = azurerm_api_management_api.function_api.name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = var.resource_group_name
  operation_id        = azurerm_api_management_api_operation.function_proxy.operation_id

  xml_content = var.policy_xml_content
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

# Wildcard operation to capture all routes for bye function
resource "azurerm_api_management_api_operation" "bye_function_proxy" {
  count               = var.enable_bye_function ? 1 : 0
  operation_id        = "bye-function-proxy"
  api_name            = azurerm_api_management_api.bye_function_api[0].name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = var.resource_group_name
  display_name        = "Bye Function Proxy"
  method              = "*"
  url_template        = "/{*path}"
  description         = "Proxy para todas las rutas y métodos de Bye Functions"

  response {
    status_code = 200
    description = "Successful response"
    representation {
      content_type = "application/json"
    }
  }
}

# Policy for the Bye Function proxy operation
resource "azurerm_api_management_api_operation_policy" "bye_function_proxy_policy" {
  count               = var.enable_bye_function ? 1 : 0
  api_name            = azurerm_api_management_api.bye_function_api[0].name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = var.resource_group_name
  operation_id        = azurerm_api_management_api_operation.bye_function_proxy[0].operation_id

  xml_content = <<-EOT
    <?xml version="1.0" encoding="UTF-8"?>
    <policies>
        <inbound>
            <base />
            <!-- Reescribir URL: /bye/bye-function -> /api/bye-function -->
            <rewrite-uri template="/api/@(context.Request.MatchedParameters["path"])" copy-unmatched-params="true" />
            <set-header name="Content-Type" exists-action="override">
                <value>application/json</value>
            </set-header>
            <set-header name="Accept" exists-action="override">
                <value>application/json</value>
            </set-header>
        </inbound>
        <backend>
            <base />
        </backend>
        <outbound>
            <base />
            <!-- Headers CORS para permitir acceso desde cualquier origen -->
            <set-header name="Access-Control-Allow-Origin" exists-action="override">
                <value>*</value>
            </set-header>
            <set-header name="Access-Control-Allow-Methods" exists-action="override">
                <value>GET, POST, PUT, DELETE, OPTIONS</value>
            </set-header>
            <set-header name="Access-Control-Allow-Headers" exists-action="override">
                <value>Content-Type, Authorization, X-Requested-With</value>
            </set-header>
        </outbound>
        <on-error>
            <base />
            <!-- Log de errores para debugging -->
            <set-header name="X-Error-Source" exists-action="override">
                <value>APIM-Bye-Functions-Proxy</value>
            </set-header>
            <set-header name="X-Requested-Path" exists-action="override">
                <value>@(context.Request.MatchedParameters.GetValueOrDefault("path", "unknown"))</value>
            </set-header>
        </on-error>
    </policies>
  EOT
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

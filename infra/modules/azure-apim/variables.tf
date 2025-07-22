# ---------------------------
# AZURE API MANAGEMENT MODULE VARIABLES
# ---------------------------

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "apim_name" {
  description = "Name of the API Management instance"
  type        = string
  default     = "apim-demo-appgw"
}

variable "publisher_name" {
  description = "Publisher name for APIM"
  type        = string
  default     = "Demo Organization"
}

variable "publisher_email" {
  description = "Publisher email for APIM"
  type        = string
  default     = "admin@mvillarreal.com"
}

variable "sku_name" {
  description = "SKU name for APIM"
  type        = string
  default     = "Developer_1"
}

variable "function_app_url" {
  description = "URL of the Function App"
  type        = string
}

variable "function_api_name" {
  description = "Name of the function API"
  type        = string
  default     = "functions-api"
}

variable "api_revision" {
  description = "API revision"
  type        = string
  default     = "1"
}

variable "function_api_display_name" {
  description = "Display name for the function API"
  type        = string
  default     = "Azure Functions API"
}

variable "function_api_path" {
  description = "Path for the function API"
  type        = string
  default     = "functions"
}

variable "api_protocols" {
  description = "Protocols for the API"
  type        = list(string)
  default     = ["https"]
}

variable "function_api_description" {
  description = "Description for the function API"
  type        = string
  default     = "Proxy para Azure Functions con reescritura automática"
}

variable "subscription_required" {
  description = "Whether subscription is required for the API"
  type        = bool
  default     = false
}

variable "function_proxy_operation_id" {
  description = "Operation ID for the function proxy"
  type        = string
  default     = "function-proxy"
}

variable "function_proxy_display_name" {
  description = "Display name for the function proxy operation"
  type        = string
  default     = "Function Proxy"
}

variable "function_proxy_method" {
  description = "HTTP method for the function proxy"
  type        = string
  default     = "*"
}

variable "function_proxy_url_template" {
  description = "URL template for the function proxy"
  type        = string
  default     = "/hello-function"
}

variable "bye_function_proxy_url_template" {
  description = "URL template for the bye function proxy"
  type        = string
  default     = "/bye-function"
}

variable "function_proxy_description" {
  description = "Description for the function proxy operation"
  type        = string
  default     = "Proxy para todas las rutas y métodos de Azure Functions"
}

variable "policy_xml_content" {
  description = "XML content for the API policy"
  type        = string
}

variable "function_backend_name" {
  description = "Name of the function backend"
  type        = string
  default     = "azure-functions-backend"
}

variable "backend_protocol" {
  description = "Protocol for the backend"
  type        = string
  default     = "http"
}

variable "function_backend_description" {
  description = "Description for the function backend"
  type        = string
  default     = "Backend para Azure Functions"
}

variable "validate_certificate_chain" {
  description = "Whether to validate certificate chain"
  type        = bool
  default     = false
}

variable "validate_certificate_name" {
  description = "Whether to validate certificate name"
  type        = bool
  default     = false
}

# ---------------------------
# MULTIPLE FUNCTION APPS SUPPORT
# ---------------------------
variable "enable_bye_function" {
  description = "Enable bye function API support"
  type        = bool
  default     = false
}

variable "bye_function_app_url" {
  description = "URL of the bye function app"
  type        = string
  default     = ""
}

variable "hello_function_policy_xml_content" {
  description = "XML content for hello-function policy"
  type        = string
  default     = ""
}

variable "bye_function_policy_xml_content" {
  description = "XML content for bye-function policy"
  type        = string
  default     = ""
}

# ---------------------------
# API SHORTCUTS FOR APPLICATION GATEWAY
# ---------------------------
variable "enable_api_shortcuts" {
  description = "Enable API shortcuts for Application Gateway integration"
  type        = bool
  default     = true
}

variable "api_hello_shortcut_url_template" {
  description = "URL template for /api/hello shortcut"
  type        = string
  default     = "/functions/api/hello"
}

variable "api_bye_shortcut_url_template" {
  description = "URL template for /api/bye shortcut"
  type        = string
  default     = "/bye/api/bye"
}

variable "api_hello_shortcut_description" {
  description = "Description for /api/hello shortcut operation"
  type        = string
  default     = "Shortcut for Application Gateway /api/hello routing"
}

variable "api_bye_shortcut_description" {
  description = "Description for /api/bye shortcut operation"
  type        = string
  default     = "Shortcut for Application Gateway /api/bye routing"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {
    Environment = "Demo"
    Purpose     = "APIManagement"
  }
}

# ---------------------------
# MONITORING VARIABLES
# ---------------------------

variable "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace for diagnostic settings. Required when enable_diagnostic_settings is true."
  type        = string
  default     = ""
}

variable "enable_diagnostic_settings" {
  description = "Enable diagnostic settings for APIM"
  type        = bool
  default     = true
}

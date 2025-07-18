# ---------------------------
# AZURE MONITORING MODULE VARIABLES
# ---------------------------

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "log_analytics_name" {
  description = "Name of the Log Analytics workspace"
  type        = string
  default     = "log-analytics-appgw"
}

variable "log_analytics_sku" {
  description = "SKU for Log Analytics workspace"
  type        = string
  default     = "PerGB2018"
}

variable "retention_days" {
  description = "Retention period in days for Log Analytics"
  type        = number
  default     = 30
}

variable "app_insights_name" {
  description = "Name of the Application Insights instance"
  type        = string
  default     = "appinsights-appgw"
}

variable "application_type" {
  description = "Application type for Application Insights"
  type        = string
  default     = "web"
}

variable "application_gateway_id" {
  description = "ID of the Application Gateway for diagnostic settings"
  type        = string
  default     = ""
}

variable "enable_application_gateway_diagnostics" {
  type        = bool
  description = "Si habilitar diagnósticos para Application Gateway"
  default     = true
}

variable "diagnostic_setting_name" {
  description = "Name of the diagnostic setting"
  type        = string
  default     = "appgw-diagnostics"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {
    Environment = "Demo"
    Purpose     = "Monitoring"
  }
}

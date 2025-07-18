# ---------------------------
# AZURE FUNCTION APP MODULE VARIABLES
# ---------------------------

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "storage_account_name" {
  description = "Name of the storage account (if empty, will be auto-generated)"
  type        = string
  default     = ""
}

variable "storage_account_tier" {
  description = "Storage account tier"
  type        = string
  default     = "Standard"
}

variable "storage_replication_type" {
  description = "Storage account replication type"
  type        = string
  default     = "LRS"
}

variable "service_plan_name" {
  description = "Name of the service plan"
  type        = string
  default     = "plan-functions-demo"
}

variable "os_type" {
  description = "OS type for the service plan"
  type        = string
  default     = "Linux"
}

variable "sku_name" {
  description = "SKU name for the service plan"
  type        = string
  default     = "Y1"
}

variable "function_app_name" {
  description = "Name of the function app (if empty, will be auto-generated)"
  type        = string
  default     = ""
}

variable "node_version" {
  description = "Node.js version for the function app"
  type        = string
  default     = "18"
}

variable "cors_allowed_origins" {
  description = "CORS allowed origins"
  type        = list(string)
  default     = ["*"]
}

variable "functions_worker_runtime" {
  description = "Functions worker runtime"
  type        = string
  default     = "node"
}

variable "website_node_default_version" {
  description = "Website node default version"
  type        = string
  default     = "~18"
}

variable "functions_extension_version" {
  description = "Functions extension version"
  type        = string
  default     = "~4"
}

variable "additional_app_settings" {
  description = "Additional app settings"
  type        = map(string)
  default     = {}
}

variable "enable_auto_deploy" {
  description = "Enable automatic deployment of function code"
  type        = bool
  default     = false
}

variable "function_code_path" {
  description = "Path to the function app code"
  type        = string
  default     = "../hello-function"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {
    Environment = "Demo"
    Purpose     = "FunctionApp"
  }
}

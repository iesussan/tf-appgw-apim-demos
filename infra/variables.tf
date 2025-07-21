# ---------------------------
# VARIABLES BÁSICAS
# ---------------------------
variable "location" { 
  description = "Azure region for all resources"
  type        = string
  default     = "westus2" 
}

variable "resource_group" { 
  description = "Name of the resource group"
  type        = string
  default     = "rg-appgw-migracion" 
}

# ---------------------------
# TAGS VARIABLES
# ---------------------------
variable "environment_tag" {
  description = "Environment tag for resources"
  type        = string
  default     = "Demo"
}

variable "project_tag" {
  description = "Project tag for main resource group"
  type        = string
  default     = "AppGW-APIM-Migration"
}

# ---------------------------
# NETWORKING VARIABLES
# ---------------------------
variable "vnet_name" {
  description = "Name of the virtual network"
  type        = string
  default     = "vnet-appgw"
}

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "appgw_subnet_name" {
  description = "Name of the Application Gateway subnet"
  type        = string
  default     = "subnet-appgw"
}

variable "appgw_subnet_address_prefixes" {
  description = "Address prefixes for Application Gateway subnet"
  type        = list(string)
  default     = ["10.0.1.0/28"]
}

variable "backend_subnet_name" {
  description = "Name of the backend subnet"
  type        = string
  default     = "subnet-backend"
}

variable "backend_subnet_address_prefixes" {
  description = "Address prefixes for backend subnet"
  type        = list(string)
  default     = ["10.0.2.0/24"]
}

variable "appgw_nsg_name" {
  description = "Name of the Application Gateway NSG"
  type        = string
  default     = "nsg-appgw-subnet"
}

variable "backend_nsg_name" {
  description = "Name of the backend NSG"
  type        = string
  default     = "nsg-backend-subnet"
}

# ---------------------------
# DNS VARIABLES
# ---------------------------
variable "public_ip_name" {
  description = "Name of the public IP for Application Gateway"
  type        = string
  default     = "pip-appgw"
}

variable "dns_zone_name" {
  description = "Name of the DNS zone"
  type        = string
  default     = "mvillarreal.com"
}

variable "api_record_name" {
  description = "Name of the API DNS record"
  type        = string
  default     = "api"
}

variable "dns_ttl" {
  description = "TTL for DNS records"
  type        = number
  default     = 300
}

# ---------------------------
# VIRTUAL MACHINE VARIABLES
# ---------------------------
variable "nic_vm1_name" {
  description = "Name of VM1 network interface"
  type        = string
  default     = "nic-vm1"
}

variable "nic_vm2_name" {
  description = "Name of VM2 network interface"
  type        = string
  default     = "nic-vm2"
}

variable "vm1_name" {
  description = "Name of VM1"
  type        = string
  default     = "vm-backend-1"
}

variable "vm2_name" {
  description = "Name of VM2"
  type        = string
  default     = "vm-backend-2"
}

variable "vm_size" {
  description = "Size of the virtual machines"
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Admin username for virtual machines"
  type        = string
  default     = "azureuser"
}

variable "admin_password" {
  description = "Admin password for virtual machines"
  type        = string
  default     = "P@ssword1234!"
  sensitive   = true
}

variable "custom_data_vm1_path" {
  description = "Path to cloud-init file for VM1"
  type        = string
  default     = "resources/cloud-init-vm1.yaml"
}

variable "custom_data_vm2_path" {
  description = "Path to cloud-init file for VM2"
  type        = string
  default     = "resources/cloud-init-vm2.yaml"
}

# ---------------------------
# FUNCTION APP VARIABLES
# ---------------------------
variable "hello_function_service_plan_name" {
  description = "Name of the hello function service plan"
  type        = string
  default     = "plan-functions-demo"
}

variable "bye_function_service_plan_name" {
  description = "Name of the bye function service plan"
  type        = string
  default     = "plan-bye-functions-demo"
}

variable "node_version" {
  description = "Node.js version for function apps"
  type        = string
  default     = "18"
}

variable "functions_worker_runtime" {
  description = "Worker runtime for function apps"
  type        = string
  default     = "node"
}

variable "enable_auto_deploy" {
  description = "Enable auto deploy for function apps"
  type        = bool
  default     = true
}

variable "hello_function_code_path" {
  description = "Path to hello function code"
  type        = string
  default     = "../hello-function"
}

variable "bye_function_code_path" {
  description = "Path to bye function code"
  type        = string
  default     = "../bye-function"
}

# ---------------------------
# MONITORING VARIABLES
# ---------------------------
variable "log_analytics_name" {
  description = "Name of the Log Analytics workspace"
  type        = string
  default     = "log-analytics-appgw"
}

variable "app_insights_name" {
  description = "Name of the Application Insights instance"
  type        = string
  default     = "appinsights-appgw"
}

variable "monitoring_retention_days" {
  description = "Retention days for monitoring logs"
  type        = number
  default     = 30
}

variable "enable_application_gateway_diagnostics" {
  description = "Enable diagnostics for Application Gateway"
  type        = bool
  default     = true
}

# ---------------------------
# API MANAGEMENT VARIABLES
# ---------------------------
variable "apim_name" {
  description = "Name of the API Management instance"
  type        = string
  default     = "apim-demo-appgw"
}

variable "apim_publisher_name" {
  description = "Publisher name for APIM"
  type        = string
  default     = "Demo Organization"
}

variable "apim_publisher_email" {
  description = "Publisher email for APIM"
  type        = string
  default     = "admin@mvillarreal.com"
}

variable "apim_sku_name" {
  description = "SKU name for APIM"
  type        = string
  default     = "Developer_1"
}

variable "enable_bye_function" {
  description = "Enable bye function API support"
  type        = bool
  default     = true
}

variable "function_api_name" {
  description = "Name of the function API"
  type        = string
  default     = "functions-api"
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

variable "apim_policy_xml_path" {
  description = "Path to APIM base policy XML file"
  type        = string
  default     = "resources/apim-base-policy.xml"
}

variable "hello_function_policy_xml_path" {
  description = "Path to hello-function policy XML file"
  type        = string
  default     = "resources/hello-function-policy.xml"
}

variable "bye_function_policy_xml_path" {
  description = "Path to bye-function policy XML file"
  type        = string
  default     = "resources/bye-function-policy.xml"
}

# ---------------------------
# APIM API SHORTCUTS VARIABLES (for Application Gateway integration)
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

# ---------------------------
# APPLICATION GATEWAY VARIABLES
# ---------------------------
variable "appgw_name" {
  description = "Name of the Application Gateway"
  type        = string
  default     = "appgw-demo"
}

variable "appgw_sku_name" {
  description = "SKU name for Application Gateway"
  type        = string
  default     = "Standard_v2"
}

variable "appgw_sku_tier" {
  description = "SKU tier for Application Gateway"
  type        = string
  default     = "Standard_v2"
}

variable "appgw_min_capacity" {
  description = "Minimum capacity for Application Gateway autoscaling"
  type        = number
  default     = 1
}

variable "appgw_max_capacity" {
  description = "Maximum capacity for Application Gateway autoscaling"
  type        = number
  default     = 3
}

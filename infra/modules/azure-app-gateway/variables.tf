# ---------------------------
# AZURE APPLICATION GATEWAY MODULE VARIABLES
# ---------------------------

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "appgw_name" {
  description = "Name of the Application Gateway"
  type        = string
  default     = "appgw-demo"
}

variable "sku_name" {
  description = "SKU name for Application Gateway"
  type        = string
  default     = "Standard_v2"
}

variable "sku_tier" {
  description = "SKU tier for Application Gateway"
  type        = string
  default     = "Standard_v2"
}

variable "min_capacity" {
  description = "Minimum capacity for autoscaling"
  type        = number
  default     = 1
}

variable "max_capacity" {
  description = "Maximum capacity for autoscaling"
  type        = number
  default     = 3
}

variable "subnet_id" {
  description = "ID of the subnet for Application Gateway"
  type        = string
}

variable "public_ip_id" {
  description = "ID of the public IP for Application Gateway"
  type        = string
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
  description = "Enable diagnostic settings for Application Gateway"
  type        = bool
  default     = true
}

variable "gateway_ip_config_name" {
  description = "Name of the gateway IP configuration"
  type        = string
  default     = "appgw-ipcfg"
}

variable "frontend_port_name" {
  description = "Name of the frontend port"
  type        = string
  default     = "port-80"
}

variable "frontend_port" {
  description = "Frontend port number"
  type        = number
  default     = 80
}

variable "frontend_ip_config_name" {
  description = "Name of the frontend IP configuration"
  type        = string
  default     = "frontend-ip"
}

# Backend Pool Names
variable "backend_pool_vm1_name" {
  description = "Name of the VM1 backend pool"
  type        = string
  default     = "backend-pool-vm1"
}

variable "backend_pool_vm2_name" {
  description = "Name of the VM2 backend pool"
  type        = string
  default     = "backend-pool-vm2"
}

variable "backend_pool_apim_name" {
  description = "Name of the APIM backend pool"
  type        = string
  default     = "backend-pool-apim"
}

# Backend IPs and hostnames
variable "vm1_private_ips" {
  description = "Private IP addresses for VM1 backend pool"
  type        = list(string)
}

variable "vm2_private_ips" {
  description = "Private IP addresses for VM2 backend pool"
  type        = list(string)
}

variable "apim_hostname" {
  description = "Hostname of the APIM instance"
  type        = string
}

# HTTP Settings
variable "http_settings_name" {
  description = "Name of the HTTP settings"
  type        = string
  default     = "http-settings"
}

variable "apim_http_settings_name" {
  description = "Name of the APIM HTTP settings"
  type        = string
  default     = "http-settings-apim"
}

variable "cookie_based_affinity" {
  description = "Cookie-based affinity setting"
  type        = string
  default     = "Disabled"
}

variable "backend_port" {
  description = "Backend port for VMs"
  type        = number
  default     = 80
}

variable "backend_protocol" {
  description = "Backend protocol for VMs"
  type        = string
  default     = "Http"
}

variable "apim_backend_port" {
  description = "Backend port for APIM"
  type        = number
  default     = 443
}

variable "apim_backend_protocol" {
  description = "Backend protocol for APIM"
  type        = string
  default     = "Https"
}

variable "request_timeout" {
  description = "Request timeout in seconds"
  type        = number
  default     = 30
}

# Health Probe
variable "apim_probe_name" {
  description = "Name of the APIM health probe"
  type        = string
  default     = "apim-health-probe"
}

variable "apim_probe_protocol" {
  description = "Protocol for APIM health probe"
  type        = string
  default     = "Https"
}

variable "apim_probe_path" {
  description = "Path for APIM health probe"
  type        = string
  default     = "/status-0123456789abcdef"
}

variable "probe_interval" {
  description = "Probe interval in seconds"
  type        = number
  default     = 30
}

variable "probe_timeout" {
  description = "Probe timeout in seconds"
  type        = number
  default     = 20
}

variable "probe_unhealthy_threshold" {
  description = "Probe unhealthy threshold"
  type        = number
  default     = 3
}

# HTTP Listener
variable "http_listener_name" {
  description = "Name of the HTTP listener"
  type        = string
  default     = "http-listener"
}

variable "listener_protocol" {
  description = "Protocol for the HTTP listener"
  type        = string
  default     = "Http"
}

# Path Map and Rules
variable "path_map_name" {
  description = "Name of the URL path map"
  type        = string
  default     = "path-map"
}

variable "vm1_path_rule_name" {
  description = "Name of the VM1 path rule"
  type        = string
  default     = "vm1-path"
}

variable "vm2_path_rule_name" {
  description = "Name of the VM2 path rule"
  type        = string
  default     = "vm2-path"
}

variable "api_path_rule_name" {
  description = "Name of the API path rule"
  type        = string
  default     = "api-path"
}

variable "functions_path_rule_name" {
  description = "Name of the functions path rule"
  type        = string
  default     = "functions-path"
}

# Paths
variable "vm1_paths" {
  description = "Paths for VM1 routing"
  type        = list(string)
  default     = ["/vm1", "/vm1/*"]
}

variable "vm2_paths" {
  description = "Paths for VM2 routing"
  type        = list(string)
  default     = ["/vm2", "/vm2/*"]
}

variable "api_paths" {
  description = "Paths for API routing"
  type        = list(string)
  default     = ["/api", "/api/*"]
}

variable "functions_paths" {
  description = "Paths for functions routing"
  type        = list(string)
  default     = ["/api/hello", "/api/hello/*", "/api/bye", "/api/bye/*"]
}

# Routing Rule
variable "routing_rule_name" {
  description = "Name of the request routing rule"
  type        = string
  default     = "rule1"
}

variable "rule_type" {
  description = "Type of the routing rule"
  type        = string
  default     = "PathBasedRouting"
}

variable "routing_rule_priority" {
  description = "Priority of the routing rule"
  type        = number
  default     = 100
}

# Rewrite Rules
variable "rewrite_rule_set_name" {
  description = "Name of the rewrite rule set"
  type        = string
  default     = "path-rewrite-rules"
}

variable "vm1_rewrite_rule_name" {
  description = "Name of the VM1 rewrite rule"
  type        = string
  default     = "rewrite-vm1-path"
}

variable "vm2_rewrite_rule_name" {
  description = "Name of the VM2 rewrite rule"
  type        = string
  default     = "rewrite-vm2-path"
}

variable "vm1_rewrite_sequence" {
  description = "Sequence for VM1 rewrite rule"
  type        = number
  default     = 100
}

variable "vm2_rewrite_sequence" {
  description = "Sequence for VM2 rewrite rule"
  type        = number
  default     = 200
}

variable "vm1_rewrite_pattern" {
  description = "Pattern for VM1 rewrite rule"
  type        = string
  default     = "^/vm1(.*)$"
}

variable "vm2_rewrite_pattern" {
  description = "Pattern for VM2 rewrite rule"
  type        = string
  default     = "^/vm2(.*)$"
}

variable "vm1_rewrite_path" {
  description = "Rewrite path for VM1"
  type        = string
  default     = "/{var_uri_path_1}"
}

variable "vm2_rewrite_path" {
  description = "Rewrite path for VM2"
  type        = string
  default     = "/{var_uri_path_1}"
}

# Dependencies
variable "dependencies" {
  description = "Resources that this module depends on"
  type        = list(any)
  default     = []
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {
    Environment = "Demo"
    Purpose     = "ApplicationGateway"
  }
}

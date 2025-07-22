# ---------------------------
# MAIN TERRAFORM CONFIGURATION
# Orquestación modularizada de la infraestructura AppGW + APIM + VMs + Function
# Prioriza creación rápida: networking -> dns -> vms -> function -> monitoring -> apim -> appgw
# ---------------------------

# Resource Group
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group
  location = var.location

  tags = {
    Environment = var.environment_tag
    Project     = var.project_tag
  }
}

# ---------------------------
# FASE 1: NETWORKING (Base de toda la infraestructura)
# ---------------------------
module "networking" {
  source = "./modules/azure-networking"

  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  
  # Override defaults if needed
  vnet_name                           = var.vnet_name
  vnet_address_space                  = var.vnet_address_space
  appgw_subnet_name                   = var.appgw_subnet_name
  appgw_subnet_address_prefixes       = var.appgw_subnet_address_prefixes
  backend_subnet_name                 = var.backend_subnet_name
  backend_subnet_address_prefixes     = var.backend_subnet_address_prefixes
  appgw_nsg_name                      = var.appgw_nsg_name
  backend_nsg_name                    = var.backend_nsg_name

  tags = {
    Environment = var.environment_tag
    Purpose     = "Networking"
  }
}

# ---------------------------
# FASE 2: DNS & PUBLIC IP (Independiente, puede ejecutarse en paralelo)
# ---------------------------
module "dns" {
  source = "./modules/azure-dns"
  
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  
  public_ip_name   = var.public_ip_name
  dns_zone_name    = var.dns_zone_name
  api_record_name  = var.api_record_name
  dns_ttl          = var.dns_ttl

  tags = {
    Environment = var.environment_tag
    Purpose     = "DNS"
  }
}

# ---------------------------
# FASE 3: VIRTUAL MACHINES (Depende de networking)
# ---------------------------
module "virtual_machines" {
  source = "./modules/azure-virtual-machine"
  
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  subnet_id           = module.networking.backend_subnet_id

  nic_vm1_name    = var.nic_vm1_name
  nic_vm2_name    = var.nic_vm2_name
  vm1_name        = var.vm1_name
  vm2_name        = var.vm2_name
  vm_size         = var.vm_size
  admin_username  = var.admin_username
  admin_password  = var.admin_password
  
  # Custom data for cloud-init
  custom_data_vm1 = filebase64("${path.module}/${var.custom_data_vm1_path}")
  custom_data_vm2 = filebase64("${path.module}/${var.custom_data_vm2_path}")

  tags = {
    Environment = var.environment_tag
    Purpose     = "BackendVMs"
  }

  depends_on = [module.networking]
}

# ---------------------------
# FASE 4: FUNCTION APPS (Independientes, pueden ejecutarse en paralelo)
# ---------------------------
module "function_app" {
  source = "./modules/azure-function-app"
  
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name

  storage_account_name         = ""  # Auto-generated
  service_plan_name           = var.hello_function_service_plan_name
  function_app_name           = ""  # Auto-generated
  node_version                = var.node_version
  functions_worker_runtime    = var.functions_worker_runtime
  enable_auto_deploy          = var.enable_auto_deploy
  function_code_path          = "${path.module}/${var.hello_function_code_path}"

  tags = {
    Environment = var.environment_tag
    Purpose     = "FunctionApp"
  }
}

module "bye_function_app" {
  source = "./modules/azure-bye-function-app"
  
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name

  storage_account_name         = ""  # Auto-generated
  service_plan_name           = var.bye_function_service_plan_name
  function_app_name           = ""  # Auto-generated
  node_version                = var.node_version
  functions_worker_runtime    = var.functions_worker_runtime
  enable_auto_deploy          = var.enable_auto_deploy
  function_code_path          = "${path.module}/${var.bye_function_code_path}"

  tags = {
    Environment = var.environment_tag
    Purpose     = "ByeFunctionApp"
  }
}

# ---------------------------
# FASE 5: MONITORING (Independiente - creado temprano)
# ---------------------------
module "monitoring" {
  source = "./modules/azure-monitoring"
  
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name

  log_analytics_name    = var.log_analytics_name
  app_insights_name     = var.app_insights_name
  retention_days        = var.monitoring_retention_days

  tags = {
    Environment = var.environment_tag
    Purpose     = "Monitoring"
  }
}

# ---------------------------
# FASE 6: API MANAGEMENT (Depende de Function App)
# Creación tardía para optimizar tiempo
# ---------------------------
module "apim" {
  source = "./modules/azure-apim"
  
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name

  apim_name           = var.apim_name
  publisher_name      = var.apim_publisher_name
  publisher_email     = var.apim_publisher_email
  sku_name            = var.apim_sku_name
  function_app_url    = module.function_app.function_app_url
  
  # Bye Function App URL (conditional)
  enable_bye_function  = var.enable_bye_function
  bye_function_app_url = module.bye_function_app.function_app_url

  # API Configuration
  function_api_name         = var.function_api_name
  function_api_display_name = var.function_api_display_name
  function_api_path         = var.function_api_path
  
  # Policy content from files
  policy_xml_content                 = file("${path.module}/${var.apim_policy_xml_path}")
  hello_function_policy_xml_content = file("${path.module}/${var.hello_function_policy_xml_path}")
  bye_function_policy_xml_content   = file("${path.module}/${var.bye_function_policy_xml_path}")

  # API Shortcuts for Application Gateway integration
  enable_api_shortcuts           = var.enable_api_shortcuts
  api_hello_shortcut_url_template = var.api_hello_shortcut_url_template
  api_bye_shortcut_url_template   = var.api_bye_shortcut_url_template

  # Monitoring configuration
  log_analytics_workspace_id = module.monitoring.log_analytics_workspace_id
  enable_diagnostic_settings = true

  tags = {
    Environment = var.environment_tag
    Purpose     = "APIManagement"
  }

  depends_on = [module.function_app, module.bye_function_app, module.monitoring]
}

# ---------------------------
# FASE 7: APPLICATION GATEWAY (Última fase - depende de TODO)
# Creación al final para optimizar tiempo de deployment
# ---------------------------
module "application_gateway" {
  source = "./modules/azure-app-gateway"
  
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  
  appgw_name    = var.appgw_name
  subnet_id     = module.networking.appgw_subnet_id
  public_ip_id  = module.dns.public_ip_id

  # Backend configurations
  vm1_private_ips = [module.virtual_machines.vm1_private_ip]
  vm2_private_ips = [module.virtual_machines.vm2_private_ip]
  apim_hostname   = module.apim.apim_gateway_hostname

  # SKU and autoscaling
  sku_name     = var.appgw_sku_name
  sku_tier     = var.appgw_sku_tier
  min_capacity = var.appgw_min_capacity
  max_capacity = var.appgw_max_capacity

  # Monitoring configuration
  log_analytics_workspace_id = module.monitoring.log_analytics_workspace_id
  enable_diagnostic_settings = true

  # Dependencies to ensure correct creation order
  dependencies = [
    module.dns.public_ip_id,
    module.networking.appgw_subnet_id,
    module.virtual_machines.vm1_id,
    module.virtual_machines.vm2_id,
    module.apim.apim_id
  ]

  tags = {
    Environment = var.environment_tag
    Purpose     = "ApplicationGateway"
  }

  depends_on = [
    module.networking,
    module.dns,
    module.virtual_machines,
    module.apim,
    module.monitoring
  ]
}



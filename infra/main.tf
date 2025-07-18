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
    Environment = "Demo"
    Project     = "AppGW-APIM-Migration"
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
  vnet_name                           = "vnet-appgw"
  vnet_address_space                  = ["10.0.0.0/16"]
  appgw_subnet_name                   = "subnet-appgw"
  appgw_subnet_address_prefixes       = ["10.0.1.0/28"]
  backend_subnet_name                 = "subnet-backend"
  backend_subnet_address_prefixes     = ["10.0.2.0/24"]
  appgw_nsg_name                      = "nsg-appgw-subnet"
  backend_nsg_name                    = "nsg-backend-subnet"

  tags = {
    Environment = "Demo"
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
  
  public_ip_name   = "pip-appgw"
  dns_zone_name    = "mvillarreal.com"
  api_record_name  = "api"
  dns_ttl          = 300

  tags = {
    Environment = "Demo"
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

  nic_vm1_name    = "nic-vm1"
  nic_vm2_name    = "nic-vm2"
  vm1_name        = "vm-backend-1"
  vm2_name        = "vm-backend-2"
  vm_size         = "Standard_B1s"
  admin_username  = "azureuser"
  admin_password  = "P@ssword1234!"
  
  # Custom data for cloud-init
  custom_data_vm1 = filebase64("${path.module}/resources/cloud-init-vm1.yaml")
  custom_data_vm2 = filebase64("${path.module}/resources/cloud-init-vm2.yaml")

  tags = {
    Environment = "Demo"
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
  service_plan_name           = "plan-functions-demo"
  function_app_name           = ""  # Auto-generated
  node_version                = "18"
  functions_worker_runtime    = "node"
  enable_auto_deploy          = true
  function_code_path          = "${path.module}/../hello-function"

  tags = {
    Environment = "Demo"
    Purpose     = "FunctionApp"
  }
}

module "bye_function_app" {
  source = "./modules/azure-bye-function-app"
  
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name

  storage_account_name         = ""  # Auto-generated
  service_plan_name           = "plan-bye-functions-demo"
  function_app_name           = ""  # Auto-generated
  node_version                = "18"
  functions_worker_runtime    = "node"
  enable_auto_deploy          = true
  function_code_path          = "${path.module}/../bye-function"

  tags = {
    Environment = "Demo"
    Purpose     = "ByeFunctionApp"
  }
}

# ---------------------------
# FASE 5: MONITORING (Independiente)
# ---------------------------
module "monitoring" {
  source = "./modules/azure-monitoring"
  
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name

  log_analytics_name    = "log-analytics-appgw"
  app_insights_name     = "appinsights-appgw"
  retention_days        = 30
  
  # Diagnósticos para Application Gateway se configuran al final
  application_gateway_id                     = module.application_gateway.application_gateway_id
  enable_application_gateway_diagnostics     = true

  tags = {
    Environment = "Demo"
    Purpose     = "Monitoring"
  }
  
  depends_on = [module.application_gateway]
}

# ---------------------------
# FASE 6: API MANAGEMENT (Depende de Function App)
# Creación tardía para optimizar tiempo
# ---------------------------
module "apim" {
  source = "./modules/azure-apim"
  
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name

  apim_name           = "apim-demo-appgw"
  publisher_name      = "Demo Organization"
  publisher_email     = "admin@mvillarreal.com"
  sku_name            = "Developer_1"
  function_app_url    = module.function_app.function_app_url
  
  # Bye Function App URL (conditional)
  enable_bye_function  = true
  bye_function_app_url = module.bye_function_app.function_app_url

  # API Configuration
  function_api_name         = "functions-api"
  function_api_display_name = "Azure Functions API"
  function_api_path         = "functions"
  
  # Policy content from file
  policy_xml_content = file("${path.module}/resources/apim-base-policy.xml")

  tags = {
    Environment = "Demo"
    Purpose     = "APIManagement"
  }

  depends_on = [module.function_app, module.bye_function_app]
}

# ---------------------------
# FASE 7: APPLICATION GATEWAY (Última fase - depende de TODO)
# Creación al final para optimizar tiempo de deployment
# ---------------------------
module "application_gateway" {
  source = "./modules/azure-app-gateway"
  
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  
  appgw_name    = "appgw-demo"
  subnet_id     = module.networking.appgw_subnet_id
  public_ip_id  = module.dns.public_ip_id

  # Backend configurations
  vm1_private_ips = [module.virtual_machines.vm1_private_ip]
  vm2_private_ips = [module.virtual_machines.vm2_private_ip]
  apim_hostname   = module.apim.apim_gateway_hostname

  # SKU and autoscaling
  sku_name     = "Standard_v2"
  sku_tier     = "Standard_v2"
  min_capacity = 1
  max_capacity = 3

  # Dependencies to ensure correct creation order
  dependencies = [
    module.dns.public_ip_id,
    module.networking.appgw_subnet_id,
    module.virtual_machines.vm1_id,
    module.virtual_machines.vm2_id,
    module.apim.apim_id
  ]

  tags = {
    Environment = "Demo"
    Purpose     = "ApplicationGateway"
  }

  depends_on = [
    module.networking,
    module.dns,
    module.virtual_machines,
    module.apim
  ]
}



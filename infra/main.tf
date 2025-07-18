# Terraform base: Infraestructura para migración de Application Gateway

# ---------------------------
# RESOURCE GROUP
# ---------------------------
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group
  location = var.location
}

# ---------------------------
# VIRTUAL NETWORK + SUBNETS
# ---------------------------
resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-appgw"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "subnet_appgw" {
  name                 = "subnet-appgw"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/28"]
}

resource "azurerm_subnet" "subnet_backend" {
  name                 = "subnet-backend"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.2.0/24"]
}

# ---------------------------
# PUBLIC IP
# ---------------------------
resource "azurerm_public_ip" "pip_appgw" {
  name                = "pip-appgw"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "nic_vm1" {
  name                = "nic-vm1"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet_backend.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_network_interface" "nic_vm2" {
  name                = "nic-vm2"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet_backend.id
    private_ip_address_allocation = "Dynamic"
  }
}
# ---------------------------
# APPLICATION GATEWAY v2
# Ventajas sobre v1:
# - Autoscaling automático
# - Mejor performance (hasta 125 Gbps vs 20 Gbps)
# - Zone redundancy support
# - Menor latencia
# - Más backend pools y listeners
# ---------------------------
resource "azurerm_application_gateway" "appgw" {
  name                = "appgw-demo"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  sku {
    name     = "Standard_v2"
    tier     = "Standard_v2"
  }
  
  # Configuración de autoscaling (ventaja de v2)
  autoscale_configuration {
    min_capacity = 1
    max_capacity = 3
  }
  gateway_ip_configuration {
    name      = "appgw-ipcfg"
    subnet_id = azurerm_subnet.subnet_appgw.id
  }
  frontend_port {
    name = "port-80"
    port = 80
  }
  frontend_ip_configuration {
    name                 = "frontend-ip"
    public_ip_address_id = azurerm_public_ip.pip_appgw.id
  }
  
  backend_address_pool {
    name  = "backend-pool-vm1"
    ip_addresses = [azurerm_network_interface.nic_vm1.private_ip_address
]
  }

  backend_address_pool {
    name  = "backend-pool-vm2"
    ip_addresses = [azurerm_network_interface.nic_vm2.private_ip_address]
  }

  backend_address_pool {
    name  = "backend-pool-apim"
    fqdns = [replace(azurerm_api_management.apim.gateway_url, "https://", "")]
  }

  backend_http_settings {
    name                  = "http-settings"
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 30
  }

  backend_http_settings {
    name                                = "http-settings-apim"
    cookie_based_affinity               = "Disabled"
    port                                = 443
    protocol                            = "Https"
    request_timeout                     = 30
    host_name                           = replace(azurerm_api_management.apim.gateway_url, "https://", "")
    probe_name                          = "apim-health-probe"
    pick_host_name_from_backend_address = false
    trusted_root_certificate_names      = []
  }

  # Health probe para APIM
  probe {
    name                = "apim-health-probe"
    protocol            = "Https"
    path                = "/status-0123456789abcdef"
    host                = replace(azurerm_api_management.apim.gateway_url, "https://", "")
    interval            = 30
    timeout             = 20
    unhealthy_threshold = 3
  }

  http_listener {
    name                           = "http-listener"
    frontend_ip_configuration_name = "frontend-ip"
    frontend_port_name             = "port-80"
    protocol                       = "Http"
  }

  # URL Path Map para routing basado en path
  url_path_map {
    name                               = "path-map"
    default_backend_address_pool_name  = "backend-pool-vm1"
    default_backend_http_settings_name = "http-settings"

    path_rule {
      name                       = "vm1-path"
      paths                      = ["/vm1", "/vm1/*"]
      backend_address_pool_name  = "backend-pool-vm1"
      backend_http_settings_name = "http-settings"
      rewrite_rule_set_name      = "path-rewrite-rules"
    }

    path_rule {
      name                       = "vm2-path"
      paths                      = ["/vm2", "/vm2/*"]
      backend_address_pool_name  = "backend-pool-vm2"
      backend_http_settings_name = "http-settings"
      rewrite_rule_set_name      = "path-rewrite-rules"
    }

    path_rule {
      name                       = "api-path"
      paths                      = ["/api", "/api/*"]
      backend_address_pool_name  = "backend-pool-apim"
      backend_http_settings_name = "http-settings-apim"
    }

    path_rule {
      name                       = "functions-path"
      paths                      = ["/functions", "/functions/*"]
      backend_address_pool_name  = "backend-pool-apim"
      backend_http_settings_name = "http-settings-apim"
    }
  }

  # Request Routing Rule con prioridad (requerido desde API 2021-08-01)
  request_routing_rule {
    name               = "rule1"
    rule_type          = "PathBasedRouting"
    http_listener_name = "http-listener"
    url_path_map_name  = "path-map"
    priority           = 100  # Prioridad: 1-20000 (menor número = mayor prioridad)
  }

  # Rewrite Rule Set para remover paths /vm1 y /vm2
  rewrite_rule_set {
    name = "path-rewrite-rules"
    
    # Regla para reescribir /vm1 a / y /vm1/* a /*
    rewrite_rule {
      name          = "rewrite-vm1-path"
      rule_sequence = 100
      
      condition {
        variable    = "var_uri_path"
        pattern     = "^/vm1(.*)$"
        ignore_case = true
        negate      = false
      }
      
      url {
        path         = "/{var_uri_path_1}"
        query_string = "{var_query_string}"
        reroute      = false
      }
    }
    
    # Regla para reescribir /vm2 a / y /vm2/* a /*
    rewrite_rule {
      name          = "rewrite-vm2-path"  
      rule_sequence = 200
      
      condition {
        variable    = "var_uri_path"
        pattern     = "^/vm2(.*)$"
        ignore_case = true
        negate      = false
      }
      
      url {
        path         = "/{var_uri_path_1}"
        query_string = "{var_query_string}"
        reroute      = false
      }
    }
  }
  depends_on = [azurerm_public_ip.pip_appgw]
}

# ---------------------------
# NETWORK INTERFACES + VMs
# ---------------------------
resource "azurerm_linux_virtual_machine" "vm1" {
  name                = "vm-backend-1"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  size                = "Standard_B1s"
  admin_username      = "azureuser"
  network_interface_ids = [azurerm_network_interface.nic_vm1.id]
  admin_password      = "P@ssword1234!"
  disable_password_authentication = false
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    name                 = "osdisk-vm1"
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "UbuntuServer"
    sku       = "18.04-LTS"
    version   = "latest"
  }
  provision_vm_agent = true
  custom_data = filebase64("${path.module}/cloud-init-vm1.yaml")
}

resource "azurerm_linux_virtual_machine" "vm2" {
  name                = "vm-backend-2"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  size                = "Standard_B1s"
  admin_username      = "azureuser"
  network_interface_ids = [azurerm_network_interface.nic_vm2.id]
  admin_password      = "P@ssword1234!"
  disable_password_authentication = false
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    name                 = "osdisk-vm2"
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "UbuntuServer"
    sku       = "18.04-LTS"
    version   = "latest"
  }
  provision_vm_agent = true
  custom_data = filebase64("${path.module}/cloud-init-vm2.yaml")
}

# ---------------------------
# NETWORK SECURITY GROUPS
# ---------------------------

# NSG para Application Gateway Subnet
resource "azurerm_network_security_group" "nsg_appgw" {
  name                = "nsg-appgw-subnet"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name

  # Permitir tráfico HTTP desde Internet
  security_rule {
    name                       = "Allow-HTTP-Inbound"
    priority                   = 1000
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  # Permitir tráfico HTTPS desde Internet (por si lo necesitas después)
  security_rule {
    name                       = "Allow-HTTPS-Inbound"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "Internet"
    destination_address_prefix = "*"
  }

  # Permitir tráfico de gestión del Application Gateway (requerido por Azure)
  security_rule {
    name                       = "Allow-AppGW-Management"
    priority                   = 1002
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "65200-65535"
    source_address_prefix      = "GatewayManager"
    destination_address_prefix = "*"
  }

  # Permitir tráfico hacia backend VMs
  security_rule {
    name                       = "Allow-Backend-Outbound"
    priority                   = 1000
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "10.0.2.0/24"  # Subnet backend
  }

  tags = {
    Environment = "Demo"
    Purpose     = "ApplicationGateway"
  }
}

# NSG para Backend VMs Subnet
resource "azurerm_network_security_group" "nsg_backend" {
  name                = "nsg-backend-subnet"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name

  # Permitir tráfico HTTP desde Application Gateway
  security_rule {
    name                       = "Allow-AppGW-HTTP"
    priority                   = 1000
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "10.0.1.0/28"  # Subnet Application Gateway
    destination_address_prefix = "*"
  }

  # Permitir SSH para administración (opcional - para troubleshooting)
  security_rule {
    name                       = "Allow-SSH-Admin"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "10.0.1.0/28"  # Solo desde subnet AppGW
    destination_address_prefix = "*"
  }

  # Permitir tráfico outbound para actualizaciones del sistema
  security_rule {
    name                       = "Allow-Internet-Outbound"
    priority                   = 1000
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "Internet"
  }

  tags = {
    Environment = "Demo"
    Purpose     = "BackendVMs"
  }
}

# Asociar NSG con la subnet del Application Gateway
resource "azurerm_subnet_network_security_group_association" "nsg_assoc_appgw" {
  subnet_id                 = azurerm_subnet.subnet_appgw.id
  network_security_group_id = azurerm_network_security_group.nsg_appgw.id
}

# Asociar NSG con la subnet de las VMs backend
resource "azurerm_subnet_network_security_group_association" "nsg_assoc_backend" {
  subnet_id                 = azurerm_subnet.subnet_backend.id
  network_security_group_id = azurerm_network_security_group.nsg_backend.id
}

# ---------------------------
# DNS ZONE PÚBLICA
# ---------------------------

# Zona DNS pública para mvillarreal.com
resource "azurerm_dns_zone" "dns_zone" {
  name                = "mvillarreal.com"
  resource_group_name = azurerm_resource_group.rg.name

  tags = {
    Environment = "Demo"
    Purpose     = "PublicDNS"
  }
}

# Registro A para api.mvillarreal.com -> Application Gateway IP
resource "azurerm_dns_a_record" "api_record" {
  name                = "api"
  zone_name           = azurerm_dns_zone.dns_zone.name
  resource_group_name = azurerm_resource_group.rg.name
  ttl                 = 300
  records             = [azurerm_public_ip.pip_appgw.ip_address]

  tags = {
    Environment = "Demo"
    Purpose     = "API-Endpoint"
  }
}

# ---------------------------
# LOG ANALYTICS & APPLICATION INSIGHTS
# ---------------------------

# Log Analytics Workspace
resource "azurerm_log_analytics_workspace" "log_workspace" {
  name                = "log-analytics-appgw"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = {
    Environment = "Demo"
    Purpose     = "Monitoring"
  }
}

# Application Insights
resource "azurerm_application_insights" "app_insights" {
  name                = "appinsights-appgw"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  workspace_id        = azurerm_log_analytics_workspace.log_workspace.id
  application_type    = "web"

  tags = {
    Environment = "Demo"
    Purpose     = "ApplicationMonitoring"
  }
}

# Diagnostic Settings para Application Gateway
resource "azurerm_monitor_diagnostic_setting" "appgw_diagnostics" {
  name                       = "appgw-diagnostics"
  target_resource_id         = azurerm_application_gateway.appgw.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.log_workspace.id

  # Logs del Application Gateway
  enabled_log {
    category = "ApplicationGatewayAccessLog"
  }

  enabled_log {
    category = "ApplicationGatewayPerformanceLog"
  }

  enabled_log {
    category = "ApplicationGatewayFirewallLog"
  }

  # Métricas del Application Gateway
  metric {
    category = "AllMetrics"
    enabled  = true
  }
}

# ---------------------------
# API MANAGEMENT
# ---------------------------

# API Management Service (SKU Developer para demo)
resource "azurerm_api_management" "apim" {
  name                = "apim-demo-appgw"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  publisher_name      = "Demo Organization"
  publisher_email     = "admin@mvillarreal.com"
  sku_name            = "Developer_1"

  tags = {
    Environment = "Demo"
    Purpose     = "APIManagement"
  }
}

# API en APIM para la Function App (proxy inteligente)
resource "azurerm_api_management_api" "function_api" {
  name                = "functions-api"
  resource_group_name = azurerm_resource_group.rg.name
  api_management_name = azurerm_api_management.apim.name
  revision            = "1"
  display_name        = "Azure Functions API"
  path                = "functions"  # Path específico para Functions
  protocols           = ["https"]
  description         = "Proxy para Azure Functions con reescritura automática"
  subscription_required = false  # No requerir subscription key

  service_url = "https://${azurerm_linux_function_app.function_app.name}.azurewebsites.net"
}

# Operación wildcard única que captura todo
resource "azurerm_api_management_api_operation" "function_proxy" {
  operation_id        = "function-proxy"
  api_name            = azurerm_api_management_api.function_api.name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = azurerm_resource_group.rg.name
  display_name        = "Function Proxy"
  method              = "*"  # Todos los métodos HTTP
  url_template        = "/{*path}"  # Captura cualquier path
  description         = "Proxy para todas las rutas y métodos de Azure Functions"

  response {
    status_code = 200
    description = "Successful response"
    representation {
      content_type = "application/json"
    }
  }
}

# Policy base para la API - aplica a todas las operaciones del proxy inteligente
resource "azurerm_api_management_api_operation_policy" "function_proxy_policy" {
  api_name            = azurerm_api_management_api.function_api.name
  api_management_name = azurerm_api_management.apim.name
  resource_group_name = azurerm_resource_group.rg.name
  operation_id        = azurerm_api_management_api_operation.function_proxy.operation_id

  xml_content = file("${path.module}/apim-base-policy.xml")
}

# Backend para la Function App en APIM
resource "azurerm_api_management_backend" "function_backend" {
  name                = "azure-functions-backend"
  resource_group_name = azurerm_resource_group.rg.name
  api_management_name = azurerm_api_management.apim.name
  protocol            = "http"
  url                 = "https://${azurerm_linux_function_app.function_app.name}.azurewebsites.net"
  description         = "Backend para Azure Functions"

  # APIM maneja automáticamente HTTPS para Azure Functions
  tls {
    validate_certificate_chain = false
    validate_certificate_name  = false
  }
}

# ---------------------------
# AZURE FUNCTION APP
# ---------------------------

# Storage Account para Function App
resource "azurerm_storage_account" "function_storage" {
  name                     = "stappgwfunc${random_string.unique.result}"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  tags = {
    Environment = "Demo"
    Purpose     = "FunctionStorage"
  }
}

# Random string para nombres únicos
resource "random_string" "unique" {
  length  = 8
  special = false
  upper   = false
}

# Service Plan para Function App
resource "azurerm_service_plan" "function_plan" {
  name                = "plan-functions-demo"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  os_type             = "Linux"
  sku_name            = "Y1"  # Consumption plan

  tags = {
    Environment = "Demo"
    Purpose     = "FunctionPlan"
  }
}

# Function App
resource "azurerm_linux_function_app" "function_app" {
  name                = "func-hello-world-${random_string.unique.result}"
  location            = var.location
  resource_group_name = azurerm_resource_group.rg.name
  service_plan_id     = azurerm_service_plan.function_plan.id
  storage_account_name       = azurerm_storage_account.function_storage.name
  storage_account_access_key = azurerm_storage_account.function_storage.primary_access_key

  site_config {
    application_stack {
      node_version = "18"
    }
    cors {
      allowed_origins = ["*"]
    }
  }

  app_settings = {
    "FUNCTIONS_WORKER_RUNTIME" = "node"
    "WEBSITE_NODE_DEFAULT_VERSION" = "~18"
    "FUNCTIONS_EXTENSION_VERSION" = "~4"
  }

  # Provisioner para desplegar el código automáticamente
  provisioner "local-exec" {
    command = <<-EOT
      echo "🚀 Desplegando código de Azure Function..."
      cd ${path.module}/../function-app
      npm install
      echo "Esperando que la Function App esté lista..."
      sleep 30
      func azure functionapp publish ${self.name} --javascript
    EOT
    
    # Solo ejecutar cuando la Function App se cree
    when = create
  }

  tags = {
    Environment = "Demo"
    Purpose     = "HelloWorldFunction"
  }
}

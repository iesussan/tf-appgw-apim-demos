# ---------------------------
# AZURE APPLICATION GATEWAY MODULE
# Provides Application Gateway v2 with path-based routing
# ---------------------------

# Application Gateway v2
resource "azurerm_application_gateway" "appgw" {
  name                = var.appgw_name
  location            = var.location
  resource_group_name = var.resource_group_name
  
  sku {
    name     = var.sku_name
    tier     = var.sku_tier
  }
  
  # Autoscaling configuration (v2 advantage)
  autoscale_configuration {
    min_capacity = var.min_capacity
    max_capacity = var.max_capacity
  }
  
  gateway_ip_configuration {
    name      = var.gateway_ip_config_name
    subnet_id = var.subnet_id
  }
  
  frontend_port {
    name = var.frontend_port_name
    port = var.frontend_port
  }
  
  frontend_ip_configuration {
    name                 = var.frontend_ip_config_name
    public_ip_address_id = var.public_ip_id
  }
  
  # Backend pools
  backend_address_pool {
    name         = var.backend_pool_vm1_name
    ip_addresses = var.vm1_private_ips
  }

  backend_address_pool {
    name         = var.backend_pool_vm2_name
    ip_addresses = var.vm2_private_ips
  }

  backend_address_pool {
    name  = var.backend_pool_apim_name
    fqdns = [var.apim_hostname]
  }

  # HTTP Settings
  backend_http_settings {
    name                  = var.http_settings_name
    cookie_based_affinity = var.cookie_based_affinity
    port                  = var.backend_port
    protocol              = var.backend_protocol
    request_timeout       = var.request_timeout
  }

  backend_http_settings {
    name                                = var.apim_http_settings_name
    cookie_based_affinity               = var.cookie_based_affinity
    port                                = var.apim_backend_port
    protocol                            = var.apim_backend_protocol
    request_timeout                     = var.request_timeout
    host_name                           = var.apim_hostname
    probe_name                          = var.apim_probe_name
    pick_host_name_from_backend_address = false
    trusted_root_certificate_names      = []
  }

  # Health probe for APIM
  probe {
    name                = var.apim_probe_name
    protocol            = var.apim_probe_protocol
    path                = var.apim_probe_path
    host                = var.apim_hostname
    interval            = var.probe_interval
    timeout             = var.probe_timeout
    unhealthy_threshold = var.probe_unhealthy_threshold
  }

  # HTTP Listener
  http_listener {
    name                           = var.http_listener_name
    frontend_ip_configuration_name = var.frontend_ip_config_name
    frontend_port_name             = var.frontend_port_name
    protocol                       = var.listener_protocol
  }

  # URL Path Map for path-based routing
  # CONFIGURACIÓN ACTUALIZADA: Default backend es APIM (clave del éxito)
  url_path_map {
    name                               = var.path_map_name
    default_backend_address_pool_name  = var.backend_pool_apim_name
    default_backend_http_settings_name = var.apim_http_settings_name

    path_rule {
      name                       = var.vm1_path_rule_name
      paths                      = var.vm1_paths
      backend_address_pool_name  = var.backend_pool_vm1_name
      backend_http_settings_name = var.http_settings_name
      rewrite_rule_set_name      = var.rewrite_rule_set_name
    }

    path_rule {
      name                       = var.vm2_path_rule_name
      paths                      = var.vm2_paths
      backend_address_pool_name  = var.backend_pool_vm2_name
      backend_http_settings_name = var.http_settings_name
      rewrite_rule_set_name      = var.rewrite_rule_set_name
    }

    # PATH RULE CONSOLIDADO: /api/* con rewrite rules para hello y bye
    path_rule {
      name                       = "api-functions-path"
      paths                      = ["/api/*"]
      backend_address_pool_name  = var.backend_pool_apim_name
      backend_http_settings_name = var.apim_http_settings_name
      rewrite_rule_set_name      = "api-rewrite-rules"
    }
  }

  # Request Routing Rule with priority
  request_routing_rule {
    name               = var.routing_rule_name
    rule_type          = var.rule_type
    http_listener_name = var.http_listener_name
    url_path_map_name  = var.path_map_name
    priority           = var.routing_rule_priority
  }

  # Rewrite Rule Set for VM paths
  rewrite_rule_set {
    name = var.rewrite_rule_set_name
    
    # Rule to rewrite /vm1 to / and /vm1/* to /*
    rewrite_rule {
      name          = var.vm1_rewrite_rule_name
      rule_sequence = var.vm1_rewrite_sequence
      
      condition {
        variable    = "var_uri_path"
        pattern     = var.vm1_rewrite_pattern
        ignore_case = true
        negate      = false
      }
      
      url {
        path         = var.vm1_rewrite_path
        query_string = "{var_query_string}"
        reroute      = false
      }
    }
    
    # Rule to rewrite /vm2 to / and /vm2/* to /*
    rewrite_rule {
      name          = var.vm2_rewrite_rule_name
      rule_sequence = var.vm2_rewrite_sequence
      
      condition {
        variable    = "var_uri_path"
        pattern     = var.vm2_rewrite_pattern
        ignore_case = true
        negate      = false
      }
      
      url {
        path         = var.vm2_rewrite_path
        query_string = "{var_query_string}"
        reroute      = false
      }
    }
  }

  # NUEVO: Rewrite Rule Set para API transformations (basado en configuración exitosa)
  rewrite_rule_set {
    name = "api-rewrite-rules"
    
    # Rule para /api/hello -> /functions/api/hello
    rewrite_rule {
      name          = "hello-api-rewrite"
      rule_sequence = 100
      
      condition {
        variable    = "var_uri_path"
        pattern     = "^/api/hello.*"
        ignore_case = true
        negate      = false
      }
      
      url {
        path         = "/functions/api/hello"
        query_string = "{var_query_string}"
        reroute      = true
      }
    }
    
    # Rule para /api/bye -> /bye/api/bye
    rewrite_rule {
      name          = "bye-api-rewrite"
      rule_sequence = 200
      
      condition {
        variable    = "var_uri_path"
        pattern     = "^/api/bye.*"
        ignore_case = true
        negate      = false
      }
      
      url {
        path         = "/bye/api/bye"
        query_string = "{var_query_string}"
        reroute      = true
      }
    }
  }
  
  depends_on = [var.dependencies]

  tags = var.tags
}

# ---------------------------
# DIAGNOSTIC SETTINGS
# Envío de logs y métricas al Log Analytics workspace
# ---------------------------

resource "azurerm_monitor_diagnostic_setting" "appgw_diagnostics" {
  count                          = var.enable_diagnostic_settings ? 1 : 0
  name                          = "${var.appgw_name}-diagnostics"
  target_resource_id            = azurerm_application_gateway.appgw.id
  log_analytics_workspace_id    = var.log_analytics_workspace_id

  # Application Gateway Access Logs (los más importantes para nuestros KQL)
  enabled_log {
    category = "ApplicationGatewayAccessLog"
  }

  # Application Gateway Performance Logs
  enabled_log {
    category = "ApplicationGatewayPerformanceLog"
  }

  # Application Gateway Firewall Logs
  enabled_log {
    category = "ApplicationGatewayFirewallLog"
  }

  # Todas las métricas de Application Gateway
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

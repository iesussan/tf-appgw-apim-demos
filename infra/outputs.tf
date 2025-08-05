# ---------------------------
# MODULAR OUTPUTS
# Outputs organizados por módulo para mejor gestión
# ---------------------------


# ---------------------------
# DNS & PUBLIC IP OUTPUTS
# ---------------------------
output "dns_info" {
  description = "DNS and Public IP information"
  value = {
    public_ip_address = module.dns.public_ip_address
    dns_zone_name     = module.dns.dns_zone_name
    name_servers      = module.dns.dns_zone_name_servers
    api_endpoint_fqdn = module.dns.api_record_fqdn
  }
}

# ---------------------------
# FUNCTION APP OUTPUTS
# ---------------------------
output "function_app_info" {
  description = "Function App information"
  value = {
    id               = module.function_app.function_app_id
    name             = module.function_app.function_app_name
    url              = module.function_app.function_app_url
    hostname         = module.function_app.function_app_default_hostname
    storage_account  = module.function_app.storage_account_name
  }
}

output "bye_function_app_info" {
  description = "Bye Function App information"
  value = {
    id               = module.bye_function_app.function_app_id
    name             = module.bye_function_app.function_app_name
    url              = module.bye_function_app.function_app_url
    hostname         = module.bye_function_app.function_app_default_hostname
    storage_account  = module.bye_function_app.storage_account_name
  }
}

# ---------------------------
# API MANAGEMENT OUTPUTS
# ---------------------------
output "apim_info" {
  description = "API Management information"
  value = {
    id                    = module.apim.apim_id
    name                  = module.apim.apim_name
    gateway_url           = module.apim.apim_gateway_url
    management_api_url    = module.apim.apim_management_api_url
    portal_url            = module.apim.apim_portal_url
    gateway_hostname      = module.apim.apim_gateway_hostname
  }
}

# ---------------------------
# MONITORING OUTPUTS
# ---------------------------
output "monitoring_info" {
  description = "Monitoring information"
  sensitive   = true
  value = {
    log_analytics = {
      id   = module.monitoring.log_analytics_workspace_id
      name = module.monitoring.log_analytics_workspace_name
    }
    application_insights = {
      id                    = module.monitoring.application_insights_id
      name                  = module.monitoring.application_insights_name
      instrumentation_key   = module.monitoring.application_insights_instrumentation_key
      connection_string     = module.monitoring.application_insights_connection_string
    }
  }
}

# ---------------------------
# TEST URLs - IMPORTANTE PARA VALIDACIÓN
# ---------------------------
output "test_urls" {
  description = "URLs para probar la infraestructura desplegada"
  value = {
    # Direct access via public IP
    api_url               = "http://${module.dns.public_ip_address}/api"
    functions_url         = "http://${module.dns.public_ip_address}/functions"
    bye_url               = "http://${module.dns.public_ip_address}/bye"
    
    # Access via DNS
    api_via_dns           = "http://${module.dns.api_record_fqdn}/api"
    functions_via_dns     = "http://${module.dns.api_record_fqdn}/functions"
    bye_via_dns           = "http://${module.dns.api_record_fqdn}/bye"
    
    # Direct Function App access
    function_direct       = "${module.function_app.function_app_url}/api/hello-function"
    bye_function_direct   = "${module.bye_function_app.function_app_url}/api/bye-function"
    
    # APIM URLs
    apim_gateway          = module.apim.apim_gateway_url
    apim_portal           = module.apim.apim_portal_url
    hello_api_via_apim    = "${module.apim.apim_gateway_url}/functions/hello-function"
    bye_api_via_apim      = "${module.apim.apim_gateway_url}/bye/bye-function"
  }
}

# ---------------------------
# DEPLOYMENT SUMMARY
# ---------------------------
output "deployment_summary" {
  description = "Resumen del deployment para validación"
  value = {
    resource_group          = azurerm_resource_group.rg.name
    location                = var.location
    public_ip               = module.dns.public_ip_address
    dns_zone                = module.dns.dns_zone_name
    function_app_deployed   = module.function_app.function_app_name != ""
    bye_function_deployed   = module.bye_function_app.function_app_name != ""
    apim_deployed           = module.apim.apim_name != ""
    monitoring_enabled      = module.monitoring.log_analytics_workspace_name != ""
  }
}

# ---------------------------
# NEXT STEPS
# ---------------------------
output "next_steps" {
  description = "Próximos pasos después del deployment"
  value = [
    "1. Configurar DNS nameservers en tu dominio provider:",
    "   ${join(", ", module.dns.dns_zone_name_servers)}",
    "",
    "2. Probar los endpoints:",
    "   - API: http://${module.dns.public_ip_address}/api",
    "   - Functions: http://${module.dns.public_ip_address}/functions",
    "",
    "3. Monitorear en Azure Portal:",
    "   - API Management: ${module.apim.apim_name}",
    "   - Log Analytics: ${module.monitoring.log_analytics_workspace_name}",
    "",
    "4. Configurar alertas según ALERTING.md"
  ]
}

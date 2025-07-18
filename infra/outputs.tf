# ---------------------------
# OUTPUTS
# ---------------------------
output "application_gateway_public_ip" {
  description = "IP pública del Application Gateway"
  value       = azurerm_public_ip.pip_appgw.ip_address
}

output "vm1_private_ip" {
  description = "IP privada de la VM1"
  value       = azurerm_network_interface.nic_vm1.private_ip_address
}

output "vm2_private_ip" {
  description = "IP privada de la VM2"
  value       = azurerm_network_interface.nic_vm2.private_ip_address
}

output "test_urls" {
  description = "URLs para probar el Application Gateway"
  value = {
    vm1_url = "http://${azurerm_public_ip.pip_appgw.ip_address}/vm1"
    vm2_url = "http://${azurerm_public_ip.pip_appgw.ip_address}/vm2"
    api_url = "http://${azurerm_public_ip.pip_appgw.ip_address}/api"
    api_via_dns = "http://api.mvillarreal.com/api"
    function_url = "https://${azurerm_linux_function_app.function_app.name}.azurewebsites.net/api/hello"
    root_url = "http://${azurerm_public_ip.pip_appgw.ip_address}/"
  }
}

output "network_summary" {
  description = "Resumen de la configuración de red"
  value = {
    vnet_address_space = azurerm_virtual_network.vnet.address_space
    appgw_subnet = azurerm_subnet.subnet_appgw.address_prefixes
    backend_subnet = azurerm_subnet.subnet_backend.address_prefixes
  }
}

output "application_gateway_info" {
  description = "Información del Application Gateway v2"
  value = {
    sku_name = "Standard_v2"
    sku_tier = "Standard_v2"
    autoscale_min = 1
    autoscale_max = 3
    features = [
      "Autoscaling automático",
      "Hasta 125 Gbps throughput", 
      "Zone redundancy ready",
      "Mejor latencia que v1",
      "Path-based routing configurado"
    ]
  }
}

output "dns_zone_info" {
  description = "Información de la zona DNS pública"
  value = {
    zone_name = azurerm_dns_zone.dns_zone.name
    name_servers = azurerm_dns_zone.dns_zone.name_servers
  }
}

output "dns_records" {
  description = "Registros DNS configurados"
  value = {
    api_endpoint = "api.mvillarreal.com"
    target_ip = azurerm_public_ip.pip_appgw.ip_address
    ttl = azurerm_dns_a_record.api_record.ttl
  }
}

output "monitoring_info" {
  description = "Información de Log Analytics y Application Insights"
  sensitive   = true
  value = {
    log_analytics_workspace_name = azurerm_log_analytics_workspace.log_workspace.name
    log_analytics_workspace_id = azurerm_log_analytics_workspace.log_workspace.workspace_id
    application_insights_name = azurerm_application_insights.app_insights.name
    application_insights_instrumentation_key = azurerm_application_insights.app_insights.instrumentation_key
    application_insights_connection_string = azurerm_application_insights.app_insights.connection_string
  }
}

output "apim_info" {
  description = "Información de API Management"
  value = {
    apim_name = azurerm_api_management.apim.name
    apim_gateway_url = azurerm_api_management.apim.gateway_url
    apim_management_api_url = azurerm_api_management.apim.management_api_url
    apim_portal_url = azurerm_api_management.apim.portal_url
    apim_sku = "Developer_1"
    hello_api_url = "${azurerm_api_management.apim.gateway_url}/hello"
    hello_api_via_appgw = "http://api.mvillarreal.com/api/hello"
  }
}

output "function_app_info" {
  description = "Información de Azure Function App"
  value = {
    function_app_name = azurerm_linux_function_app.function_app.name
    function_app_url = "https://${azurerm_linux_function_app.function_app.name}.azurewebsites.net"
    function_endpoint = "https://${azurerm_linux_function_app.function_app.name}.azurewebsites.net/api/hello"
    storage_account_name = azurerm_storage_account.function_storage.name
  }
}

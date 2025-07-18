# ---------------------------
# AZURE APPLICATION GATEWAY MODULE OUTPUTS
# ---------------------------

output "application_gateway_id" {
  description = "ID of the Application Gateway"
  value       = azurerm_application_gateway.appgw.id
}

output "application_gateway_name" {
  description = "Name of the Application Gateway"
  value       = azurerm_application_gateway.appgw.name
}

output "backend_pools" {
  description = "All backend address pools"
  value       = azurerm_application_gateway.appgw.backend_address_pool
}

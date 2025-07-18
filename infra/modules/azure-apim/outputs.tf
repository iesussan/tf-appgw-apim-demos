# ---------------------------
# AZURE API MANAGEMENT MODULE OUTPUTS
# ---------------------------

output "apim_id" {
  description = "ID of the API Management instance"
  value       = azurerm_api_management.apim.id
}

output "apim_name" {
  description = "Name of the API Management instance"
  value       = azurerm_api_management.apim.name
}

output "apim_gateway_url" {
  description = "Gateway URL of the API Management instance"
  value       = azurerm_api_management.apim.gateway_url
}

output "apim_management_api_url" {
  description = "Management API URL of the API Management instance"
  value       = azurerm_api_management.apim.management_api_url
}

output "apim_portal_url" {
  description = "Portal URL of the API Management instance"
  value       = azurerm_api_management.apim.portal_url
}

output "function_api_id" {
  description = "ID of the function API"
  value       = azurerm_api_management_api.function_api.id
}

output "function_backend_id" {
  description = "ID of the function backend"
  value       = azurerm_api_management_backend.function_backend.id
}

output "apim_gateway_hostname" {
  description = "Hostname of the APIM gateway (without https://)"
  value       = replace(azurerm_api_management.apim.gateway_url, "https://", "")
}

# ---------------------------
# BYE FUNCTION API OUTPUTS (Conditional)
# ---------------------------

output "bye_function_api_id" {
  description = "ID of the bye function API"
  value       = var.bye_function_app_url != "" ? azurerm_api_management_api.bye_function_api[0].id : ""
}

output "bye_function_backend_id" {
  description = "ID of the bye function backend"
  value       = var.bye_function_app_url != "" ? azurerm_api_management_backend.bye_function_backend[0].id : ""
}

output "bye_function_api_path" {
  description = "Path of the bye function API"
  value       = var.bye_function_app_url != "" ? azurerm_api_management_api.bye_function_api[0].path : ""
}

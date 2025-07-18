# ---------------------------
# AZURE FUNCTION APP MODULE OUTPUTS
# ---------------------------

output "function_app_id" {
  description = "ID of the function app"
  value       = azurerm_linux_function_app.function_app.id
}

output "function_app_name" {
  description = "Name of the function app"
  value       = azurerm_linux_function_app.function_app.name
}

output "function_app_default_hostname" {
  description = "Default hostname of the function app"
  value       = azurerm_linux_function_app.function_app.default_hostname
}

output "function_app_url" {
  description = "URL of the function app"
  value       = "https://${azurerm_linux_function_app.function_app.default_hostname}"
}

output "storage_account_id" {
  description = "ID of the storage account"
  value       = azurerm_storage_account.function_storage.id
}

output "storage_account_name" {
  description = "Name of the storage account"
  value       = azurerm_storage_account.function_storage.name
}

output "service_plan_id" {
  description = "ID of the service plan"
  value       = azurerm_service_plan.function_plan.id
}

output "service_plan_name" {
  description = "Name of the service plan"
  value       = azurerm_service_plan.function_plan.name
}

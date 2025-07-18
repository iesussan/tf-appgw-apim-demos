# ---------------------------
# AZURE NETWORKING MODULE OUTPUTS
# ---------------------------

output "vnet_id" {
  description = "ID of the virtual network"
  value       = azurerm_virtual_network.vnet.id
}

output "vnet_name" {
  description = "Name of the virtual network"
  value       = azurerm_virtual_network.vnet.name
}

output "vnet_address_space" {
  description = "Address space of the virtual network"
  value       = azurerm_virtual_network.vnet.address_space
}

output "appgw_subnet_id" {
  description = "ID of the Application Gateway subnet"
  value       = azurerm_subnet.subnet_appgw.id
}

output "appgw_subnet_name" {
  description = "Name of the Application Gateway subnet"
  value       = azurerm_subnet.subnet_appgw.name
}

output "appgw_subnet_address_prefixes" {
  description = "Address prefixes of the Application Gateway subnet"
  value       = azurerm_subnet.subnet_appgw.address_prefixes
}

output "backend_subnet_id" {
  description = "ID of the backend subnet"
  value       = azurerm_subnet.subnet_backend.id
}

output "backend_subnet_name" {
  description = "Name of the backend subnet"
  value       = azurerm_subnet.subnet_backend.name
}

output "backend_subnet_address_prefixes" {
  description = "Address prefixes of the backend subnet"
  value       = azurerm_subnet.subnet_backend.address_prefixes
}

output "appgw_nsg_id" {
  description = "ID of the Application Gateway NSG"
  value       = azurerm_network_security_group.nsg_appgw.id
}

output "backend_nsg_id" {
  description = "ID of the backend NSG"
  value       = azurerm_network_security_group.nsg_backend.id
}

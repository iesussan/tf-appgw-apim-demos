# ---------------------------
# AZURE DNS MODULE OUTPUTS
# ---------------------------

output "public_ip_id" {
  description = "ID of the public IP"
  value       = azurerm_public_ip.pip_appgw.id
}

output "public_ip_address" {
  description = "IP address of the public IP"
  value       = azurerm_public_ip.pip_appgw.ip_address
}

output "dns_zone_id" {
  description = "ID of the DNS zone"
  value       = azurerm_dns_zone.dns_zone.id
}

output "dns_zone_name" {
  description = "Name of the DNS zone"
  value       = azurerm_dns_zone.dns_zone.name
}

output "dns_zone_name_servers" {
  description = "Name servers of the DNS zone"
  value       = azurerm_dns_zone.dns_zone.name_servers
}

output "api_record_fqdn" {
  description = "FQDN of the API record"
  value       = azurerm_dns_a_record.api_record.fqdn
}

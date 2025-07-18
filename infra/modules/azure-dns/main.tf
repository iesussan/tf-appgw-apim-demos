# ---------------------------
# AZURE DNS MODULE
# Provides DNS zone and public IP for Application Gateway
# ---------------------------

# Public IP for Application Gateway
resource "azurerm_public_ip" "pip_appgw" {
  name                = var.public_ip_name
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = var.tags
}

# Public DNS Zone
resource "azurerm_dns_zone" "dns_zone" {
  name                = var.dns_zone_name
  resource_group_name = var.resource_group_name

  tags = var.tags
}

# DNS A record for API endpoint
resource "azurerm_dns_a_record" "api_record" {
  name                = var.api_record_name
  zone_name           = azurerm_dns_zone.dns_zone.name
  resource_group_name = var.resource_group_name
  ttl                 = var.dns_ttl
  records             = [azurerm_public_ip.pip_appgw.ip_address]

  tags = var.tags
}

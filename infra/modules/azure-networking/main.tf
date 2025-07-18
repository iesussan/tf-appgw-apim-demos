# ---------------------------
# AZURE NETWORKING MODULE
# Provides VNet, subnets, and network security groups
# ---------------------------

# Virtual Network
resource "azurerm_virtual_network" "vnet" {
  name                = var.vnet_name
  address_space       = var.vnet_address_space
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = var.tags
}

# Application Gateway Subnet
resource "azurerm_subnet" "subnet_appgw" {
  name                 = var.appgw_subnet_name
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = var.appgw_subnet_address_prefixes
}

# Backend VMs Subnet
resource "azurerm_subnet" "subnet_backend" {
  name                 = var.backend_subnet_name
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = var.backend_subnet_address_prefixes
}

# NSG for Application Gateway Subnet
resource "azurerm_network_security_group" "nsg_appgw" {
  name                = var.appgw_nsg_name
  location            = var.location
  resource_group_name = var.resource_group_name

  # Allow HTTP traffic from Internet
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

  # Allow HTTPS traffic from Internet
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

  # Allow Application Gateway management traffic (required by Azure)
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

  # Allow traffic to backend VMs
  security_rule {
    name                       = "Allow-Backend-Outbound"
    priority                   = 1000
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = var.backend_subnet_address_prefixes[0]
  }

  tags = var.tags
}

# NSG for Backend VMs Subnet
resource "azurerm_network_security_group" "nsg_backend" {
  name                = var.backend_nsg_name
  location            = var.location
  resource_group_name = var.resource_group_name

  # Allow HTTP traffic from Application Gateway
  security_rule {
    name                       = "Allow-AppGW-HTTP"
    priority                   = 1000
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = var.appgw_subnet_address_prefixes[0]
    destination_address_prefix = "*"
  }

  # Allow SSH for administration (optional - for troubleshooting)
  security_rule {
    name                       = "Allow-SSH-Admin"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.appgw_subnet_address_prefixes[0]
    destination_address_prefix = "*"
  }

  # Allow outbound traffic for system updates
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

  tags = var.tags
}

# Associate NSG with Application Gateway subnet
resource "azurerm_subnet_network_security_group_association" "nsg_assoc_appgw" {
  subnet_id                 = azurerm_subnet.subnet_appgw.id
  network_security_group_id = azurerm_network_security_group.nsg_appgw.id
}

# Associate NSG with backend VMs subnet
resource "azurerm_subnet_network_security_group_association" "nsg_assoc_backend" {
  subnet_id                 = azurerm_subnet.subnet_backend.id
  network_security_group_id = azurerm_network_security_group.nsg_backend.id
}

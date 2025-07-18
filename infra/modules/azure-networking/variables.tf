# ---------------------------
# AZURE NETWORKING MODULE VARIABLES
# ---------------------------

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "vnet_name" {
  description = "Name of the virtual network"
  type        = string
  default     = "vnet-appgw"
}

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "appgw_subnet_name" {
  description = "Name of the Application Gateway subnet"
  type        = string
  default     = "subnet-appgw"
}

variable "appgw_subnet_address_prefixes" {
  description = "Address prefixes for the Application Gateway subnet"
  type        = list(string)
  default     = ["10.0.1.0/28"]
}

variable "backend_subnet_name" {
  description = "Name of the backend subnet"
  type        = string
  default     = "subnet-backend"
}

variable "backend_subnet_address_prefixes" {
  description = "Address prefixes for the backend subnet"
  type        = list(string)
  default     = ["10.0.2.0/24"]
}

variable "appgw_nsg_name" {
  description = "Name of the Application Gateway NSG"
  type        = string
  default     = "nsg-appgw-subnet"
}

variable "backend_nsg_name" {
  description = "Name of the backend NSG"
  type        = string
  default     = "nsg-backend-subnet"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {
    Environment = "Demo"
    Purpose     = "Networking"
  }
}

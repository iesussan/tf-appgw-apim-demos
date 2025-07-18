# ---------------------------
# AZURE DNS MODULE VARIABLES
# ---------------------------

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "public_ip_name" {
  description = "Name of the public IP"
  type        = string
  default     = "pip-appgw"
}

variable "dns_zone_name" {
  description = "Name of the DNS zone"
  type        = string
  default     = "mvillarreal.com"
}

variable "api_record_name" {
  description = "Name of the API DNS record"
  type        = string
  default     = "api"
}

variable "dns_ttl" {
  description = "TTL for DNS records"
  type        = number
  default     = 300
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {
    Environment = "Demo"
    Purpose     = "DNS"
  }
}

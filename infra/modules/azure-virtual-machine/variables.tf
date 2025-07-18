# ---------------------------
# AZURE VIRTUAL MACHINE MODULE VARIABLES
# ---------------------------

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet for VMs"
  type        = string
}

variable "nic_vm1_name" {
  description = "Name of the first VM's network interface"
  type        = string
  default     = "nic-vm1"
}

variable "nic_vm2_name" {
  description = "Name of the second VM's network interface"
  type        = string
  default     = "nic-vm2"
}

variable "vm1_name" {
  description = "Name of the first virtual machine"
  type        = string
  default     = "vm-backend-1"
}

variable "vm2_name" {
  description = "Name of the second virtual machine"
  type        = string
  default     = "vm-backend-2"
}

variable "vm_size" {
  description = "Size of the virtual machines"
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Admin username for VMs"
  type        = string
  default     = "azureuser"
}

variable "admin_password" {
  description = "Admin password for VMs"
  type        = string
  sensitive   = true
  default     = "P@ssword1234!"
}

variable "storage_account_type" {
  description = "Storage account type for OS disk"
  type        = string
  default     = "Standard_LRS"
}

variable "image_publisher" {
  description = "VM image publisher"
  type        = string
  default     = "Canonical"
}

variable "image_offer" {
  description = "VM image offer"
  type        = string
  default     = "UbuntuServer"
}

variable "image_sku" {
  description = "VM image SKU"
  type        = string
  default     = "18.04-LTS"
}

variable "image_version" {
  description = "VM image version"
  type        = string
  default     = "latest"
}

variable "custom_data_vm1" {
  description = "Custom data for VM1 (base64 encoded)"
  type        = string
  default     = null
}

variable "custom_data_vm2" {
  description = "Custom data for VM2 (base64 encoded)"
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {
    Environment = "Demo"
    Purpose     = "BackendVMs"
  }
}

# ---------------------------
# AZURE VIRTUAL MACHINE MODULE
# Provides VMs with network interfaces for backend services
# ---------------------------

# Network Interface for VM1
resource "azurerm_network_interface" "nic_vm1" {
  name                = var.nic_vm1_name
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }

  tags = var.tags
}

# Network Interface for VM2
resource "azurerm_network_interface" "nic_vm2" {
  name                = var.nic_vm2_name
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }

  tags = var.tags
}

# Virtual Machine 1
resource "azurerm_linux_virtual_machine" "vm1" {
  name                = var.vm1_name
  location            = var.location
  resource_group_name = var.resource_group_name
  size                = var.vm_size
  admin_username      = var.admin_username
  network_interface_ids = [azurerm_network_interface.nic_vm1.id]
  admin_password      = var.admin_password
  disable_password_authentication = false

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = var.storage_account_type
    name                 = "${var.vm1_name}-osdisk"
  }

  source_image_reference {
    publisher = var.image_publisher
    offer     = var.image_offer
    sku       = var.image_sku
    version   = var.image_version
  }

  provision_vm_agent = true
  custom_data = var.custom_data_vm1

  tags = var.tags
}

# Virtual Machine 2
resource "azurerm_linux_virtual_machine" "vm2" {
  name                = var.vm2_name
  location            = var.location
  resource_group_name = var.resource_group_name
  size                = var.vm_size
  admin_username      = var.admin_username
  network_interface_ids = [azurerm_network_interface.nic_vm2.id]
  admin_password      = var.admin_password
  disable_password_authentication = false

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = var.storage_account_type
    name                 = "${var.vm2_name}-osdisk"
  }

  source_image_reference {
    publisher = var.image_publisher
    offer     = var.image_offer
    sku       = var.image_sku
    version   = var.image_version
  }

  provision_vm_agent = true
  custom_data = var.custom_data_vm2

  tags = var.tags
}

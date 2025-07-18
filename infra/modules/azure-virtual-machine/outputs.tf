# ---------------------------
# AZURE VIRTUAL MACHINE MODULE OUTPUTS
# ---------------------------

output "vm1_id" {
  description = "ID of the first virtual machine"
  value       = azurerm_linux_virtual_machine.vm1.id
}

output "vm2_id" {
  description = "ID of the second virtual machine"
  value       = azurerm_linux_virtual_machine.vm2.id
}

output "vm1_name" {
  description = "Name of the first virtual machine"
  value       = azurerm_linux_virtual_machine.vm1.name
}

output "vm2_name" {
  description = "Name of the second virtual machine"
  value       = azurerm_linux_virtual_machine.vm2.name
}

output "vm1_private_ip" {
  description = "Private IP address of the first virtual machine"
  value       = azurerm_network_interface.nic_vm1.private_ip_address
}

output "vm2_private_ip" {
  description = "Private IP address of the second virtual machine"
  value       = azurerm_network_interface.nic_vm2.private_ip_address
}

output "nic_vm1_id" {
  description = "ID of the first VM's network interface"
  value       = azurerm_network_interface.nic_vm1.id
}

output "nic_vm2_id" {
  description = "ID of the second VM's network interface"
  value       = azurerm_network_interface.nic_vm2.id
}

output "vnet_id" {
  value       = azurerm_virtual_network.spoke.id
  description = "Virtual Network ID of the Spoke network"
}

output "vm_private_ip" {
  value       = azurerm_network_interface.vm_nic.ip_configuration[0].private_ip_address
  description = "Private IP of the deployed Spoke test VM"
}

output "vm_id" {
  value       = azurerm_linux_virtual_machine.vm.id
  description = "Virtual Machine Resource ID for execution diagnostics"
}

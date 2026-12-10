output "vnet_id" {
  value       = azurerm_virtual_network.hub.id
  description = "The VNet ID of the Hub VNet"
}

output "vnet_name" {
  value       = azurerm_virtual_network.hub.name
  description = "The Name of the Hub VNet"
}

output "firewall_private_ip" {
  value       = azurerm_firewall.fw.ip_configuration[0].private_ip_address
  description = "Private IP of the Azure Firewall for routing configurations"
}

output "log_analytics_workspace_id" {
  value       = azurerm_log_analytics_workspace.law.workspace_id
  description = "The Workspace Client ID of the Log Analytics Workspace"
}

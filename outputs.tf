output "firewall_private_ip" {
  value       = module.hub.firewall_private_ip
  description = "Private IP address of the firewall"
}

output "spoke_vm_private_ips" {
  value = {
    for k, v in module.spokes : k => v.vm_private_ip
  }
  description = "The private IPs of our spoke workload machines"
}

variable "resource_group_name" {
  type        = string
  description = "Name of the target resource group"
}

variable "location" {
  type        = string
  description = "Target Azure region for the Spoke resources"
  validation {
    condition     = var.location == "swedencentral"
    error_message = "This capstone must only be deployed in the 'swedencentral' (Sweden Central) region."
  }
}

variable "spoke_name" {
  type        = string
  description = "The name of this specific spoke instance (e.g. spoke1, spoke2)"
}

variable "vnet_address_space" {
  type        = list(string)
  description = "The CIDR address space for the spoke virtual network"
}

variable "workload_subnet_prefix" {
  type        = list(string)
  description = "The subnet prefix for snet-workload"
}

variable "hub_vnet_id" {
  type        = string
  description = "VNet ID of the Hub VNet to peer against"
}

variable "hub_vnet_name" {
  type        = string
  description = "Name of the Hub VNet for peering definitions"
}

variable "firewall_private_ip" {
  type        = string
  description = "Private IP of the Azure Firewall to configure as the next hop"
}

variable "tags" {
  type        = map(string)
  description = "Standard capstone tagging policy metadata"
}

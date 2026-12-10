variable "resource_group_name" {
  type        = string
  description = "Name of the target resource group"
}

variable "location" {
  type        = string
  description = "Target Azure region for the Hub resources"
  validation {
    condition     = var.location == "swedencentral"
    error_message = "This capstone must only be deployed in the 'swedencentral' (Sweden Central) region."
  }
}

variable "vnet_address_space" {
  type        = list(string)
  description = "Address space for the Hub VNet"
  default     = ["10.0.0.0/16"]
}

variable "shared_subnet_prefix" {
  type        = list(string)
  description = "Address prefix for snet-shared"
  default     = ["10.0.1.0/24"]
}

variable "firewall_subnet_prefix" {
  type        = list(string)
  description = "Address prefix for AzureFirewallSubnet"
  default     = ["10.0.2.0/26"]
}

variable "firewall_mgmt_subnet_prefix" {
  type        = list(string)
  description = "Address prefix for AzureFirewallManagementSubnet"
  default     = ["10.0.3.0/26"]
}

variable "tags" {
  type        = map(string)
  description = "Standard capstone tagging policy metadata"
}

variable "resource_group_name" {
  type        = string
  description = "The target capstone resource group"
  default     = "rg-capstone-u08"
}

variable "location" {
  type        = string
  description = "Target Azure region"
  default     = "swedencentral"
}

variable "tags" {
  type        = map(string)
  description = "Standard capstone metadata tagging policy"
  default     = {
    owner       = "znur@deloitte.co.uk"
    environment = "test"
    managed_by  = "terraform"
    costcentre  = "u08-capstone"
  }
}

variable "spokes_config" {
  type = map(object({
    vnet_address_space     = list(string)
    workload_subnet_prefix = list(string)
  }))
  description = "Configuration mapping for creating Spoke networks dynamically"
  default = {
    spoke1 = {
      vnet_address_space     = ["10.1.0.0/16"]
      workload_subnet_prefix = ["10.1.1.0/24"]
    }
    spoke2 = {
      vnet_address_space     = ["10.2.0.0/16"]
      workload_subnet_prefix = ["10.2.1.0/24"]
    }
  }
}

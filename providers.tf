terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.90.0"
    }
  }
  backend "azurerm" {
    resource_group_name  = "rg-capstone-u08"
    storage_account_name = "stcapstoneu08tfstate"
    container_name       = "tfstate"
    key                  = "terraform.tfstate"
    use_oidc             = true # Passwordless Entra ID authentication
  }
}

provider "azurerm" {
  features {}
  use_oidc = true # Passwordless OIDC deployment
}

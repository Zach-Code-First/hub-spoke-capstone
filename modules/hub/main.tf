# 1. Hub Virtual Network
resource "azurerm_virtual_network" "hub" {
  name                = "vnet-hub-sdc"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

# 2. Shared/Runner Subnet
resource "azurerm_subnet" "shared" {
  name                 = "snet-shared"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = var.shared_subnet_prefix
}

# 3. Dedicated Firewall Subnet
resource "azurerm_subnet" "fw" {
  name                 = "AzureFirewallSubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = var.firewall_subnet_prefix
}

# 4. Dedicated Firewall Management Subnet
resource "azurerm_subnet" "fw_mgmt" {
  name                 = "AzureFirewallManagementSubnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = var.firewall_mgmt_subnet_prefix
}

# 5. Public IPs for Firewall and Management
resource "azurerm_public_ip" "fw_pip" {
  name                = "pip-fw-sdc"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_public_ip" "fw_mgmt_pip" {
  name                = "pip-fw-mgmt-sdc"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

# 6. Azure Firewall Policy (Basic SKU)
resource "azurerm_firewall_policy" "fw_policy" {
  name                = "fwp-hub-sdc"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "Basic"
  tags                = var.tags
}

# 7. Azure Firewall Network Rule (Allow Spoke 1 -> Spoke 2)
resource "azurerm_firewall_policy_rule_collection_group" "rules" {
  name               = "fwp-rules-sdc"
  firewall_policy_id = azurerm_firewall_policy.fw_policy.id
  priority           = 100

  network_rule_collection {
    name     = "nrc-internal-routing"
    priority = 100
    action   = "Allow"

    rule {
      name                  = "allow-spoke1-to-spoke2"
      protocols             = ["ICMP", "TCP", "UDP"]
      source_addresses      = ["10.1.0.0/16"]
      destination_addresses = ["10.2.0.0/16"]
      destination_ports     = ["*"]
    }
  }
}

# 8. Azure Firewall Basic Deployment
resource "azurerm_firewall" "fw" {
  name                = "afw-hub-sdc"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Basic"
  firewall_policy_id  = azurerm_firewall_policy.fw_policy.id
  tags                = var.tags

  ip_configuration {
    name                 = "fw-ipconfig"
    subnet_id            = azurerm_subnet.fw.id
    public_ip_address_id = azurerm_public_ip.fw_pip.id
  }

  management_ip_configuration {
    name                 = "fw-mgmt-ipconfig"
    subnet_id            = azurerm_subnet.fw_mgmt.id
    public_ip_address_id = azurerm_public_ip.fw_mgmt_pip.id
  }
}

# 9. Log Analytics Workspace
resource "azurerm_log_analytics_workspace" "law" {
  name                = "law-hub-test-sdc"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

# 10. Enable Diagnostic Settings for Firewall logs
resource "azurerm_monitor_diagnostic_setting" "fw_logs" {
  name                       = "ds-fw-logs-sdc"
  target_resource_id         = azurerm_firewall.fw.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id

  enabled_log {
    category = "AZFWNetworkRule"
  }
}

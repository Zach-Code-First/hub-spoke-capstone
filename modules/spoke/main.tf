# 1. Spoke Virtual Network
resource "azurerm_virtual_network" "spoke" {
  name                = "vnet-${var.spoke_name}-sdc"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

# 2. Spoke Workload Subnet
resource "azurerm_subnet" "workload" {
  name                 = "snet-workload"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.spoke.name
  address_prefixes     = var.workload_subnet_prefix
}

# 3. Route Table (UDR) - Force cross-spoke traffic to go through Azure Firewall Basic
resource "azurerm_route_table" "udr" {
  name                          = "rt-${var.spoke_name}-sdc"
  location                      = var.location
  resource_group_name           = var.resource_group_name
  disable_bgp_route_propagation = false
  tags                          = var.tags

  route {
    name                   = "route-cross-spoke"
    address_prefix         = "10.0.0.0/8"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.firewall_private_ip
  }
}

# Associate Route Table to Spoke Workload Subnet
resource "azurerm_subnet_route_table_association" "udr_assoc" {
  subnet_id      = azurerm_subnet.workload.id
  route_table_id = azurerm_route_table.udr.id
}

# 4. Network Security Group (NSG) - Allows internal ICMP
resource "azurerm_network_security_group" "nsg" {
  name                = "nsg-${var.spoke_name}-sdc"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  security_rule {
    name                       = "allow-internal-icmp"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Icmp"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "10.0.0.0/8"
    destination_address_prefix = "10.0.0.0/8"
  }
}

# Associate NSG with Workload Subnet
resource "azurerm_subnet_network_security_group_association" "nsg_assoc" {
  subnet_id                 = azurerm_subnet.workload.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

# 5. Network Peerings
resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  name                         = "peer-${var.spoke_name}-to-hub"
  resource_group_name          = var.resource_group_name
  virtual_network_name         = azurerm_virtual_network.spoke.name
  remote_virtual_network_id    = var.hub_vnet_id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
}

resource "azurerm_virtual_network_peering" "hub_to_spoke" {
  name                         = "peer-hub-to-${var.spoke_name}"
  resource_group_name          = var.resource_group_name
  virtual_network_name         = var.hub_vnet_name
  remote_virtual_network_id    = azurerm_virtual_network.spoke.id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
}

# 6. Spoke Test VM (Standard_B1s, Private IP only)
resource "azurerm_network_interface" "vm_nic" {
  name                = "nic-vm-${var.spoke_name}-sdc"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.workload.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "vm" {
  name                            = "vm-${var.spoke_name}-sdc"
  resource_group_name             = var.resource_group_name
  location                        = var.location
  size                            = "Standard_D2as_v5"
  admin_username                  = "capstoneadmin"
  disable_password_authentication = true
  tags                            = var.tags

  network_interface_ids = [
    azurerm_network_interface.vm_nic.id,
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    name                 = "osdisk-vm-${var.spoke_name}-sdc"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts-gen2"
    version   = "latest"
  }

  admin_ssh_key {
    username   = "capstoneadmin"
    public_key = file("${path.module}/../../keys/id_rsa.pub")
  }
}

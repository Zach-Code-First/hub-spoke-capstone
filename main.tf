# 1. Deploy the central Hub module
module "hub" {
  source              = "./modules/hub"
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
}

# 2. Deploy Spoke Networks Dynamically
module "spokes" {
  for_each            = var.spokes_config
  source              = "./modules/spoke"
  spoke_name          = each.key
  resource_group_name = var.resource_group_name
  location            = var.location
  vnet_address_space  = each.value.vnet_address_space
  workload_subnet_prefix = each.value.workload_subnet_prefix
  
  # Inject outputs from the Hub module dynamically
  hub_vnet_id         = module.hub.vnet_id
  hub_vnet_name       = module.hub.vnet_name
  firewall_private_ip = module.hub.firewall_private_ip
  tags                = var.tags
}

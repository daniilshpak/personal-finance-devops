module "resource_group" {
  source = "../modules/resource-group"

  name     = "${var.project_name}-${var.environment}-rg"
  location = var.location
}

module "networking" {
  source = "../modules/networking"

  resource_group_name = module.resource_group.name
  location            = module.resource_group.location

  vnet_name          = "${var.project_name}-${var.environment}-vnet"
  vnet_address_space = ["10.0.0.0/16"]

  aks_subnet_address_prefixes        = ["10.0.1.0/24"]
  postgresql_subnet_address_prefixes = ["10.0.2.0/24"]
}

module "aks" {
  source = "../modules/aks"

  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  cluster_name        = "${var.project_name}-${var.environment}-aks"
  subnet_id           = module.networking.aks_subnet_id

  node_count = 1
  vm_size    = "Standard_D4as_v5"
}
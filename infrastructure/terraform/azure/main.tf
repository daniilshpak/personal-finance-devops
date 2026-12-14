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

module "postgresql" {
  source = "../modules/postgresql"

  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  server_name         = "${var.project_name}-${var.environment}-postgresql"

  subnet_id           = module.networking.postgresql_subnet_id
  private_dns_zone_id = module.networking.postgresql_private_dns_zone_id

  administrator_login    = "financeadmin"
  administrator_password = var.postgresql_admin_password

  database_name = "finance_db"
  sku_name      = "B_Standard_B1ms"
  storage_mb    = 32768

  # Ensure the private DNS zone is linked to the VNet before server creation.
  depends_on = [module.networking]
}

module "key_vault" {
  source = "../modules/key-vault"

  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  key_vault_name      = "${var.project_name}-${var.environment}-kv-ds"
}

module "backend_identity" {
  source = "../modules/workload-identity"

  resource_group_name  = module.resource_group.name
  location             = module.resource_group.location
  identity_name        = "${var.project_name}-${var.environment}-backend-identity"
  oidc_issuer_url      = module.aks.oidc_issuer_url
  namespace            = "finance"
  service_account_name = "finance-backend"
  secret_scope         = "${module.key_vault.key_vault_id}/secrets/backend-database-url"
}

module "migration_identity" {
  source = "../modules/workload-identity"

  resource_group_name  = module.resource_group.name
  location             = module.resource_group.location
  identity_name        = "${var.project_name}-${var.environment}-migration-identity"
  oidc_issuer_url      = module.aks.oidc_issuer_url
  namespace            = "finance"
  service_account_name = "finance-migration"
  secret_scope         = "${module.key_vault.key_vault_id}/secrets/migration-database-url"
}

module "postgres_exporter_identity" {
  source = "../modules/workload-identity"

  resource_group_name  = module.resource_group.name
  location             = module.resource_group.location
  identity_name        = "${var.project_name}-${var.environment}-postgres-exporter-identity"
  oidc_issuer_url      = module.aks.oidc_issuer_url
  namespace            = "monitoring"
  service_account_name = "postgres-exporter"
  secret_scope         = "${module.key_vault.key_vault_id}/secrets/postgres-exporter-password"
}

module "alertmanager_identity" {
  source = "../modules/workload-identity"

  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  identity_name       = "${var.project_name}-${var.environment}-alertmanager-identity"

  oidc_issuer_url      = module.aks.oidc_issuer_url
  namespace            = "monitoring"
  service_account_name = "monitoring-kube-prometheus-alertmanager"

  secret_scope = "${module.key_vault.key_vault_id}/secrets/telegram-bot-token"
}
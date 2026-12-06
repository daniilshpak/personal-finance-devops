data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "this" {
  name                = var.key_vault_name
  location            = var.location
  resource_group_name = var.resource_group_name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"

  # Manage access to secrets through Azure RBAC.
  rbac_authorization_enabled = true

  # Protect secrets against accidental deletion.
  soft_delete_retention_days = 7
  purge_protection_enabled   = true
}

# Allow the current Azure identity to manage Key Vault secrets.
resource "azurerm_role_assignment" "secrets_officer" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}
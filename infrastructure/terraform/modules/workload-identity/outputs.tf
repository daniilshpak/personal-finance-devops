output "client_id" {
  description = "Client ID of the workload managed identity"
  value       = azurerm_user_assigned_identity.this.client_id
}
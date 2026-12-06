output "backend_identity_client_id" {
  description = "Client ID of the backend managed identity"
  value       = module.backend_identity.client_id
}

output "migration_identity_client_id" {
  description = "Client ID of the migration managed identity"
  value       = module.migration_identity.client_id
}
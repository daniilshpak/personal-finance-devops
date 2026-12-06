output "aks_subnet_id" {
  description = "ID of the subnet used by AKS nodes"
  value       = azurerm_subnet.aks.id
}

output "postgresql_subnet_id" {
  description = "ID of the delegated PostgreSQL subnet"
  value       = azurerm_subnet.postgresql.id
}

output "postgresql_private_dns_zone_id" {
  description = "ID of the PostgreSQL private DNS zone"
  value       = azurerm_private_dns_zone.postgresql.id
}
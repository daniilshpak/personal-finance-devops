variable "resource_group_name" {
  description = "Resource group for networking resources"
  type        = string
}

variable "location" {
  description = "Azure region for networking resources"
  type        = string
}

variable "vnet_name" {
  description = "Virtual network name"
  type        = string
}

variable "vnet_address_space" {
  description = "Address space of the virtual network"
  type        = list(string)
}

variable "aks_subnet_address_prefixes" {
  description = "Address prefixes for the AKS subnet"
  type        = list(string)
}

variable "postgresql_subnet_address_prefixes" {
  description = "Address prefixes for the PostgreSQL subnet"
  type        = list(string)
}
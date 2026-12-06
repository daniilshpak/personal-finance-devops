variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region for Terraform state storage"
  type        = string
  default     = "swedencentral"
}

variable "resource_group_name" {
  description = "Resource group for Terraform state storage"
  type        = string
  default     = "finance-tfstate-rg"
}

variable "storage_account_name" {
  description = "Globally unique storage account name"
  type        = string
}

variable "container_name" {
  description = "Blob container for Terraform state files"
  type        = string
  default     = "tfstate"
}
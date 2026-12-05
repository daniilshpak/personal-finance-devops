variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "location" {
  description = "Azure region for infrastructure resources"
  type        = string
  default     = "swedencentral"
}

variable "project_name" {
  description = "Project name used as a resource naming prefix"
  type        = string
  default     = "finance"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "production"
}

variable "postgresql_admin_password" {
  description = "PostgreSQL administrator password"
  type        = string
  sensitive   = true
}
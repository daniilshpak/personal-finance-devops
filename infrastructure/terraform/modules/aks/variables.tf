variable "resource_group_name" {
  description = "Resource group for the AKS cluster"
  type        = string
}

variable "location" {
  description = "Azure region for the AKS cluster"
  type        = string
}

variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet used by AKS nodes"
  type        = string
}

variable "node_count" {
  description = "Number of nodes in the default node pool"
  type        = number
}

variable "vm_size" {
  description = "Virtual machine size for AKS nodes"
  type        = string
}
variable "resource_group_name" {
  description = "Name of the Azure Resource Group"
  type        = string
  default     = "fastapi-aks-rg"
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "East US"
}

variable "acr_name" {
  description = "Name of the Azure Container Registry"
  type        = string
  default     = "fastapiacr3643"
}

variable "storage_account_name" {
  description = "Name of the Storage Account for Terraform state"
  type        = string
  default     = "tfstate3643"
}

variable "aks_cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
  default     = "fastapi-aks01"
}

variable "aks_dns_prefix" {
  description = "DNS prefix for AKS cluster"
  type        = string
  default     = "fastapi"
}

variable "aks_node_count" {
  description = "Number of nodes in the default node pool"
  type        = number
  default     = 2
}

variable "aks_vm_size" {
  description = "VM size for AKS nodes"
  type        = string
  default     = "standard_dc16ads_cc_v5" # More widely available in Azure subscriptions
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "dev"
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default = {
    Environment = "dev"
    ManagedBy   = "Terraform"
    Project     = "FastAPI-AKS"
  }
}





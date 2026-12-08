############################################
# Resource Group Outputs
############################################
output "resource_group_name" {
  description = "Name of the resource group"
  value       = data.azurerm_resource_group.rg.name
}

output "resource_group_location" {
  description = "Location of the resource group"
  value       = data.azurerm_resource_group.rg.location
}


############################################
# AKS Cluster Outputs
############################################
output "aks_cluster_name" {
  description = "Name of the AKS cluster"
  value       = azurerm_kubernetes_cluster.aks.name
}

output "aks_cluster_id" {
  description = "ID of the AKS cluster"
  value       = azurerm_kubernetes_cluster.aks.id
}

output "aks_fqdn" {
  description = "FQDN of the AKS cluster"
  value       = azurerm_kubernetes_cluster.aks.fqdn
}

output "kube_config" {
  description = "Kubernetes configuration for connecting to AKS"
  value       = azurerm_kubernetes_cluster.aks.kube_config_raw
  sensitive   = true
}


############################################
# ACR Outputs
############################################
output "acr_name" {
  description = "Name of the container registry"
  value       = data.azurerm_container_registry.acr.name
}

output "acr_login_server" {
  description = "Login server for the container registry"
  value       = data.azurerm_container_registry.acr.login_server
}

output "acr_admin_username" {
  description = "Admin username for ACR"
  value       = data.azurerm_container_registry.acr.admin_username
  sensitive   = true
}


############################################
# Storage Account Outputs
############################################
output "storage_account_name" {
  description = "Name of the storage account for Terraform state"
  value       = data.azurerm_storage_account.tfstate.name
}

output "storage_account_primary_blob_endpoint" {
  description = "Primary blob endpoint for storage account"
  value       = data.azurerm_storage_account.tfstate.primary_blob_endpoint
}

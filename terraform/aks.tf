############################################
# AKS Cluster
# Creates new AKS cluster in existing resource group
############################################
resource "azurerm_kubernetes_cluster" "aks" {
  name                = var.aks_cluster_name
  location            = data.azurerm_resource_group.rg.location
  resource_group_name = data.azurerm_resource_group.rg.name
  dns_prefix          = var.aks_dns_prefix
  tags                = var.tags

  default_node_pool {
    name       = "system"
    node_count = var.aks_node_count
    vm_size    = var.aks_vm_size
  }

  identity {
    type = "SystemAssigned"
  }

  lifecycle {
    ignore_changes = [
      tags,
      default_node_pool[0].node_count  # Allow manual scaling
    ]
  }
}


############################################
# ACR Pull Role Assignment (DISABLED)
# Grant AKS permission to pull images from existing ACR
#
# DISABLED: This requires the service principal to have "User Access Administrator" 
# role which the Azure DevOps pipeline SP doesn't have.
#
# ALTERNATIVE: Manually create this role assignment using:
#   az role assignment create \
#     --assignee $(az aks show -g fastapi-aks-rg -n fastapi-aks --query identityProfile.kubeletidentity.objectId -o tsv) \
#     --role AcrPull \
#     --scope $(az acr show -n fastapiacr3643 --query id -o tsv)
############################################
# resource "azurerm_role_assignment" "aks_acr_pull" {
#   scope                = data.azurerm_container_registry.acr.id
#   role_definition_name = "AcrPull"
#   principal_id         = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
# 
#   depends_on = [
#     azurerm_kubernetes_cluster.aks
#   ]
# }

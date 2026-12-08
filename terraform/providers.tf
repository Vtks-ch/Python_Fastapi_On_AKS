terraform {
  # Remote backend configuration for Azure Storage
  # State file will be stored in Azure Blob Storage for persistence across pipeline runs
  backend "azurerm" {
    resource_group_name  = "fastapi-aks-rg"
    storage_account_name = "tfstate3643"
    container_name       = "tfstate"
    key                  = "terraform.tfstate"
  }

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }

    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.0"
    }

    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
  }
}


# Azure provider
provider "azurerm" {
  features {}
}

# Helm provider - connects to AKS cluster dynamically
# Uses try() to handle import phase when AKS doesn't exist yet
provider "helm" {
  kubernetes {
    host                   = try(azurerm_kubernetes_cluster.aks.kube_config[0].host, "")
    client_certificate     = try(base64decode(azurerm_kubernetes_cluster.aks.kube_config[0].client_certificate), "")
    client_key             = try(base64decode(azurerm_kubernetes_cluster.aks.kube_config[0].client_key), "")
    cluster_ca_certificate = try(base64decode(azurerm_kubernetes_cluster.aks.kube_config[0].cluster_ca_certificate), "")
  }
}

# Kubernetes provider - for direct k8s resources if needed
# Uses try() to handle import phase when AKS doesn't exist yet
provider "kubernetes" {
  host                   = try(azurerm_kubernetes_cluster.aks.kube_config[0].host, "")
  client_certificate     = try(base64decode(azurerm_kubernetes_cluster.aks.kube_config[0].client_certificate), "")
  client_key             = try(base64decode(azurerm_kubernetes_cluster.aks.kube_config[0].client_key), "")
  cluster_ca_certificate = try(base64decode(azurerm_kubernetes_cluster.aks.kube_config[0].cluster_ca_certificate), "")
}

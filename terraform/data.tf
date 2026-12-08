############################################
# Current Azure client configuration
############################################
data "azurerm_client_config" "current" {}


############################################
# EXISTING RESOURCE GROUP
############################################
data "azurerm_resource_group" "rg" {
  name = var.resource_group_name
}


############################################
# EXISTING ACR (Container Registry)
############################################
data "azurerm_container_registry" "acr" {
  name                = var.acr_name
  resource_group_name = var.resource_group_name
}


############################################
# EXISTING STORAGE ACCOUNT
# (Used for Terraform backend state storage)
############################################
data "azurerm_storage_account" "tfstate" {
  name                = var.storage_account_name
  resource_group_name = var.resource_group_name
}

# Terraform variables for FastAPI on AKS
# Auto-generated based on existing Azure resources

# Resource Group Configuration (EXISTING)
resource_group_name = "fastapi-aks-rg"
location            = "East US"

# Container Registry Configuration (EXISTING)
acr_name = "fastapiacr3643"

# AKS Configuration (WILL BE CREATED)
aks_cluster_name = "fastapi-aks"
aks_dns_prefix   = "fastapi"
aks_node_count   = 2
aks_vm_size      = "standard_dc16ads_cc_v5" # Changed from Standard_D2s_v5 - more widely available

# Environment
environment = "dev"

# Tags
tags = {
  Environment = "dev"
  ManagedBy   = "Terraform"
  Project     = "FastAPI-AKS"
  Owner       = "DevOps Team"
}



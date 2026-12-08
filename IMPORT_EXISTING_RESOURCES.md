# Import Existing Azure Resources - Quick Guide

Since you already have Resource Group and Container Registry created in Azure, you need to import them into Terraform state before running the pipeline.

## Your Existing Resources

Based on your Azure Portal screenshot:
- **Resource Group**: `fastapi-aks-rg`
- **Container Registry**: `fastapiacr3643`
- **Location**: East US
- **Subscription**: Microsoft Azure Sponsorship

## Quick Import Commands

### Step 1: Get Your Subscription ID

```bash
az login
az account show --query id -o tsv
```

Copy the output (your subscription ID).

### Step 2: Navigate to Terraform Directory

```bash
cd "d:\ROR\Devops-ROR\Azure Devops With AKS Cluster\Python-Fastapi on AKS\Python_Fastapi_On_AKS_Feb\Python_Fastapi_On_AKS-main\terraform"
```

### Step 3: Initialize Terraform

```bash
terraform init -reconfigure
```

### Step 4: Import Resources

Replace `YOUR-SUBSCRIPTION-ID` with the ID from Step 1:

```bash
# Import Resource Group
terraform import azurerm_resource_group.rg "/subscriptions/YOUR-SUBSCRIPTION-ID/resourceGroups/fastapi-aks-rg"

# Import Container Registry
terraform import azurerm_container_registry.acr "/subscriptions/YOUR-SUBSCRIPTION-ID/resourceGroups/fastapi-aks-rg/providers/Microsoft.ContainerRegistry/registries/fastapiacr3643"
```

### Step 5: Verify Import

```bash
terraform plan
```

**Expected output:**
```
Plan: X to add, Y to change, 0 to destroy.
```

**⚠️ IMPORTANT:** 
- Should show **0 to destroy**
- Should show AKS cluster will be **created** (not destroyed)
- RG and ACR should show minimal or no changes

## Example Commands (Copy-Paste Ready)

If your subscription ID is `70f97ccb-7c6f-4e3c-9b7f-1eae198329fc`:

```bash
# Navigate to terraform directory
cd "d:\ROR\Devops-ROR\Azure Devops With AKS Cluster\Python-Fastapi on AKS\Python_Fastapi_On_AKS_Feb\Python_Fastapi_On_AKS-main\terraform"

# Initialize
terraform init -reconfigure

# Import Resource Group
terraform import azurerm_resource_group.rg "/subscriptions/70f97ccb-7c6f-4e3c-9b7f-1eae198329fc/resourceGroups/fastapi-aks-rg"

# Import ACR
terraform import azurerm_container_registry.acr "/subscriptions/70f97ccb-7c6f-4e3c-9b7f-1eae198329fc/resourceGroups/fastapi-aks-rg/providers/Microsoft.ContainerRegistry/registries/fastapiacr3643"

# Verify
terraform plan
```

## What Happens Next?

After importing:

1. ✅ **Resource Group** and **ACR** are now managed by Terraform
2. ✅ They **will NOT be destroyed** by Terraform
3. ✅ Azure DevOps pipeline can now run successfully
4. ✅ Pipeline will **create AKS cluster** (new resource)
5. ✅ Pipeline will deploy your FastAPI application

## After Import - Push to GitHub

Once resources are imported, you can push to GitHub:

```bash
cd "d:\ROR\Devops-ROR\Azure Devops With AKS Cluster\Python-Fastapi on AKS\Python_Fastapi_On_AKS_Feb\Python_Fastapi_On_AKS-main"

git add .
git commit -m "Initial commit with imported resources"
git push origin main
```

The Azure DevOps pipeline will automatically trigger and deploy your application!

## Troubleshooting

### Error: Resource already exists

This means the resource is already in the Terraform state. You can skip the import for that resource.

### Error: Cannot import - resource not found

Check that:
- Subscription ID is correct
- Resource names match exactly (case-sensitive)
- You're logged into the right Azure account

### Terraform wants to destroy resources

**STOP!** Don't run `terraform apply`. 

Check:
1. `terraform.tfvars` has the correct names
2. Location matches exactly ("East US" not "eastus")
3. ACR name is correct and lowercase

---

**Ready?** Run the import commands above, then proceed with GitHub setup in `GITHUB_SETUP.md`!

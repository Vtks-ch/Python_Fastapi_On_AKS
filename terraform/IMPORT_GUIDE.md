# Importing Existing Azure Resources into Terraform

This guide will help you import your existing Azure Resource Group and Container Registry into Terraform state without destroying them.

## Prerequisites

Before you begin:

1. ✅ Ensure you have the Azure CLI installed and logged in
2. ✅ Ensure Terraform is installed (v1.0+)
3. ✅ Know the exact names of your existing resources

## Step 1: Update terraform.tfvars

Copy the example file and update with your actual resource names:

```powershell
cd terraform
Copy-Item terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and update these values:
- `resource_group_name` - Your existing resource group name
- `acr_name` - Your existing container registry name
- `location` - Your Azure region (e.g., "East US", "West US 2")

## Step 2: Initialize Terraform

```powershell
cd terraform
terraform init -reconfigure
```

This will download the required providers.

## Step 3: Get Resource IDs

You need to get the full Azure resource IDs for import. Run these commands:

### Get Resource Group ID

```powershell
$rgName = "fastapi-aks-rg"  # Replace with your RG name
az group show --name $rgName --query id -o tsv
```

Example output: `/subscriptions/70f97ccb-7c6f-4e3c-9b7f-1eae198329fc/resourceGroups/fastapi-aks-rg`

### Get Container Registry ID

```powershell
$rgName = "fastapi-aks-rg"  # Replace with your RG name
$acrName = "fastapiacr3643"  # Replace with your ACR name
az acr show --name $acrName --resource-group $rgName --query id -o tsv
```

Example output: `/subscriptions/70f97ccb-7c6f-4e3c-9b7f-1eae198329fc/resourceGroups/fastapi-aks-rg/providers/Microsoft.ContainerRegistry/registries/fastapiacr3643`

## Step 4: Import Resources

### Import Resource Group

```powershell
# Replace with your actual resource ID from Step 3
terraform import azurerm_resource_group.rg "/subscriptions/YOUR-SUBSCRIPTION-ID/resourceGroups/YOUR-RG-NAME"
```

Example:
```powershell
terraform import azurerm_resource_group.rg "/subscriptions/70f97ccb-7c6f-4e3c-9b7f-1eae198329fc/resourceGroups/fastapi-aks-rg"
```

### Import Container Registry

```powershell
# Replace with your actual resource ID from Step 3
terraform import azurerm_container_registry.acr "/subscriptions/YOUR-SUBSCRIPTION-ID/resourceGroups/YOUR-RG-NAME/providers/Microsoft.ContainerRegistry/registries/YOUR-ACR-NAME"
```

Example:
```powershell
terraform import azurerm_container_registry.acr "/subscriptions/70f97ccb-7c6f-4e3c-9b7f-1eae198329fc/resourceGroups/fastapi-aks-rg/providers/Microsoft.ContainerRegistry/registries/fastapiacr3643"
```

## Step 5: Verify Import

Run a Terraform plan to verify no changes are needed:

```powershell
terraform plan
```

### Expected Output

You should see something like:
```
No changes. Your infrastructure matches the configuration.
```

Or if there are minor differences (like tags), you should see:
```
Plan: 0 to add, 2 to change, 0 to destroy.
```

**⚠️ IMPORTANT: If you see any resources to be destroyed, STOP and review the configuration!**

## Step 6: Apply Any Necessary Updates

If there are minor differences (like tags or admin_enabled), apply them:

```powershell
terraform apply
```

## Troubleshooting

### Error: Resource already exists

If you get an error that the resource already exists when running `terraform apply`, it means you need to import it first (go back to Step 4).

### Error: Invalid provider configuration

This was the error in your screenshot. It's now fixed by updating the `providers.tf` file to connect to AKS dynamically.

### Terraform wants to recreate resources

If `terraform plan` shows it wants to destroy and recreate resources:

1. **Check your terraform.tfvars** - Make sure the names match exactly
2. **Check the location** - Must match exactly (case-sensitive)
3. **Review the SKU** - Make sure it matches your existing ACR SKU

## Next Steps

After successfully importing resources:

1. ✅ Update Azure DevOps pipeline service connections
2. ✅ Run the pipeline to deploy AKS and FastAPI application
3. ✅ Verify the deployment

## Notes

- The imported resources will now be managed by Terraform
- Future changes should be made through Terraform or imported again
- The `prevent_destroy = false` setting allows Terraform to manage the resources
- Always run `terraform plan` before `terraform apply` to review changes

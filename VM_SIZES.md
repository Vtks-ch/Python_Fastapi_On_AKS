# Azure VM Size Availability Check

If you encounter VM size errors, use these commands to find available VM sizes for your subscription:

## Check Available VM Sizes

```powershell
# List all available VM sizes in East US
az vm list-sizes --location eastus --output table

# Filter for specific series (e.g., B-series, D-series)
az vm list-sizes --location eastus --query "[?starts_with(name, 'Standard_B')]" --output table
az vm list-sizes --location eastus --query "[?starts_with(name, 'Standard_D')]" --output table
```

## Recommended VM Sizes for AKS

### Budget-Friendly (Good for Dev/Test)
- `Standard_B2s` - 2 vCPUs, 4 GB RAM (✅ **Now configured**)
- `Standard_B2ms` - 2 vCPUs, 8 GB RAM
- `Standard_DS2_v2` - 2 vCPUs, 7 GB RAM

### Production (Better Performance)
- `Standard_D2s_v3` - 2 vCPUs, 8 GB RAM
- `Standard_D4s_v3` - 4 vCPUs, 16 GB RAM
- `Standard_D2s_v5` - 2 vCPUs, 8 GB RAM (requires availability)

### High Performance
- `Standard_D4s_v5` - 4 vCPUs, 16 GB RAM
- `Standard_E4s_v3` - 4 vCPUs, 32 GB RAM

## Change VM Size

To use a different VM size, edit `terraform/terraform.tfvars`:

```hcl
aks_vm_size = "Standard_B2s"  # Change to your preferred size
```

## Check Your Quota

```powershell
# Check your subscription quota
az vm list-usage --location eastus --output table
```

## Common Errors

### Error: "VM size not allowed"
**Solution**: The VM size is not available in your subscription/region. Use the commands above to find available sizes.

### Error: "Quota exceeded"
**Solution**: Request quota increase in Azure Portal:
1. Portal → Subscriptions → Your subscription
2. Usage + quotas
3. Search for the VM family
4. Request increase

## After Changing VM Size

```powershell
# Navigate to terraform directory
cd terraform

# Verify the change
terraform plan

# Run pipeline again or apply manually
terraform apply
```

---

**Current Configuration**: Using `Standard_B2s` (2 vCPUs, 4 GB RAM) - suitable for development/testing.

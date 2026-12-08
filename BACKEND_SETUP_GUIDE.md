# Terraform Backend Configuration - Deployment Guide

This guide walks you through setting up Terraform remote backend to fix the "resource already exists" error in your Azure DevOps pipeline.

## Problem Summary

Your pipeline is failing because Terraform state is not persisted between runs. Each execution starts fresh, trying to recreate resources that already exist in Azure.

## Quick Start (3 Steps)

### Step 1: Setup Backend Storage

Run the automated setup script:

```powershell
cd "d:\ROR\Devops-ROR\Azure Devops With AKS Cluster\Python-Fastapi on AKS\Python_Fastapi_On_AKS_Feb\Python_Fastapi_On_AKS-main"

.\scripts\setup-terraform-backend.ps1
```

**What this does:**
- ✓ Creates storage account `tfstate3643` (if doesn't exist)
- ✓ Creates blob container `tfstate` 
- ✓ Configures security settings
- ✓ Verifies everything is ready

**Expected output:**
```
✓ Logged in to Azure
✓ Resource group 'fastapi-aks-rg' already exists
✓ Storage account created successfully
✓ Blob container created successfully
Backend Setup Complete!
```

---

### Step 2: Initialize Terraform with Backend

Navigate to terraform directory and initialize:

```powershell
cd terraform

# Initialize with the new backend
terraform init

# You should see: "Successfully configured the backend"
```

**Expected behavior:**
- Terraform will prompt to migrate existing state (if any)
- Enter "yes" if prompted
- State file will be uploaded to Azure Storage

---

### Step 3: Import Existing Resources

Import your existing Azure resources into Terraform state:

```powershell
# Still in the terraform directory
..\scripts\import-existing-resources.ps1
```

**What this does:**
- ✓ Imports Resource Group `fastapi-aks-rg`
- ✓ Imports Container Registry `fastapiacr3643`
- ✓ Checks for AKS cluster (imports if exists)
- ✓ Runs `terraform plan` to verify

**Expected plan output:**
```
Plan: X to add, Y to change, 0 to destroy.
```

> **IMPORTANT:** Should show **0 to destroy**. Imported resources should show minimal changes.

---

## Deploy Changes

After completing the above steps:

### 1. Commit and Push

```powershell
cd "d:\ROR\Devops-ROR\Azure Devops With AKS Cluster\Python-Fastapi on AKS\Python_Fastapi_On_AKS_Feb\Python_Fastapi_On_AKS-main"

git add .
git commit -m "Configure Terraform remote backend in Azure Storage"
git push origin main
```

### 2. Monitor Pipeline

1. Go to Azure DevOps
2. Navigate to Pipelines
3. Watch the triggered pipeline run
4. Terraform Init should now succeed
5. Terraform Apply should recognize existing resources

---

## Verification Checklist

After pipeline completes:

- [ ] **Terraform Init:** Shows "Successfully configured the backend"
- [ ] **Terraform Plan:** Shows 0 resources to destroy
- [ ] **Terraform Apply:** Completes without "already exists" errors
- [ ] **Azure Storage:** State file visible in blob container
- [ ] **Pipeline:** All stages complete successfully

---

## Verify State File

Check that state is stored in Azure:

```powershell
# View state file in blob storage
az storage blob list `
  --container-name tfstate `
  --account-name tfstate3643 `
  --output table

# Expected output:
# Name                  Blob Type    Length
# terraform.tfstate     BlockBlob    XXXXX
```

---

## Troubleshooting

### Error: "Backend initialization required"

**Solution:** Run `terraform init` in the terraform directory

### Error: "Storage account not found"

**Solution:** Re-run `.\scripts\setup-terraform-backend.ps1`

### Error: "Resource already in state"

**Solution:** Resource already imported, skip to next resource

### Pipeline still fails after setup

**Checklist:**
1. [ ] Backend storage created successfully
2. [ ] `providers.tf` updated with backend block
3. [ ] `azure-pipelines.yml` updated with new init command
4. [ ] Changes committed and pushed to GitHub
5. [ ] Service connection has access to storage account

**Grant storage access to service principal:**
```powershell
# Get your service principal object ID from Azure DevOps service connection
# Then grant Storage Blob Data Contributor role

az role assignment create `
  --role "Storage Blob Data Contributor" `
  --assignee <SERVICE-PRINCIPAL-OBJECT-ID> `
  --scope "/subscriptions/<SUBSCRIPTION-ID>/resourceGroups/fastapi-aks-rg/providers/Microsoft.Storage/storageAccounts/tfstate3643"
```

---

## What Changed

### Files Modified

1. **[terraform/providers.tf](file:///d:/ROR/Devops-ROR/Azure%20Devops%20With%20AKS%20Cluster/Python-Fastapi%20on%20AKS/Python_Fastapi_On_AKS_Feb/Python_Fastapi_On_AKS-main/terraform/providers.tf)**
   - Added `backend "azurerm"` configuration
   - State now stored in Azure Storage

2. **[azure-pipelines.yml](file:///d:/ROR/Devops-ROR/Azure%20Devops%20With%20AKS%20Cluster/Python-Fastapi%20on%20AKS/Python_Fastapi_On_AKS_Feb/Python_Fastapi_On_AKS-main/azure-pipelines.yml)**
   - Updated Terraform Init task
   - Added backend configuration parameters

### Files Created

3. **[scripts/setup-terraform-backend.ps1](file:///d:/ROR/Devops-ROR/Azure%20Devops%20With%20AKS%20Cluster/Python-Fastapi%20on%20AKS/Python_Fastapi_On_AKS_Feb/Python_Fastapi_On_AKS-main/scripts/setup-terraform-backend.ps1)**
   - Automated backend storage setup

4. **[scripts/import-existing-resources.ps1](file:///d:/ROR/Devops-ROR/Azure%20Devops%20With%20AKS%20Cluster/Python-Fastapi%20on%20AKS/Python_Fastapi_On_AKS_Feb/Python_Fastapi_On_AKS-main/scripts/import-existing-resources.ps1)**
   - Imports existing resources into state

---

## Need Help?

**Common Questions:**

**Q: Do I need to run the setup script every time?**
A: No, only once. Backend storage persists.

**Q: Do I need to run import script for every deployment?**
A: No, only once after backend setup. After import, state is maintained automatically.

**Q: What if I add new resources manually in Azure?**
A: Import them using `terraform import` command before running apply.

**Q: Can I run terraform locally now?**
A: Yes! After backend setup, terraform works both locally and in pipeline with the same state.

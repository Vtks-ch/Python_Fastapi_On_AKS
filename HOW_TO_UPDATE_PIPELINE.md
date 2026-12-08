# How to Update Your Azure DevOps Pipeline

## Current Situation

You're running the pipeline in Azure DevOps, but it's **still using the OLD code** with the backend errors. The fixes I made are only on your local machine and need to be uploaded to Azure DevOps.

## Solution: 3 Options

### Option 1: Upload Files Manually to Azure Repos (Easiest)

Since Azure DevOps is already running your pipeline, you're likely using **Azure Repos** (not GitHub).

**Steps:**

1. **Go to Azure DevOps** in your browser
2. Navigate to **Repos** → **Files**
3. Click **Upload file(s)**
4. Upload these modified files:
   - `azure-pipelines.yml`
   - `terraform/terraform.tfvars`
   - `terraform/variables.tf`
   - `terraform/backend.tf.disabled`
5. Add commit message: "Fix backend and VM size issues"
6. Click **Commit**
7. **Run the pipeline again**

### Option 2: Push via Git Command Line

If your Azure Repo is already set up:

```powershell
cd "d:\ROR\Devops-ROR\Azure Devops With AKS Cluster\Python-Fastapi on AKS\Python_Fastapi_On_AKS_Feb\Python_Fastapi_On_AKS-main"

# Configure git (first time only)
git config user.email "your-email@example.com"
git config user.name "Your Name"

# Add remote (replace with YOUR Azure Repos URL)
git remote add origin https://dev.azure.com/YOUR-ORG/YOUR-PROJECT/_git/YOUR-REPO

# Stage all changes
git add .

# Commit
git commit -m "Fix: Backend disabled, VM size changed to Standard_B2s"

# Push to Azure Repos
git push -u origin main
```

**To find your Azure Repos URL:**
1. Go to Azure DevOps → Repos
2. Click **Clone**
3. Copy the HTTPS URL

### Option 3: Copy Files Directly in Azure DevOps UI

**Quickest method:**

1. Open **Azure DevOps** → **Repos** → **Files**

2. **Update `azure-pipelines.yml`:**
   - Click on the file
   - Click **Edit**
   - Replace the entire "Infrastructure" stage (around lines 52-90) with:

```yaml
- stage: Infrastructure
  displayName: 'Deploy Azure Infrastructure'
  dependsOn: Build
  jobs:
  - job: Terraform
    displayName: 'Terraform Deploy'
    steps:
    
    - task: TerraformInstaller@0
      displayName: 'Install Terraform'
      inputs:
        terraformVersion: 'latest'
    
    - task: AzureCLI@2
      displayName: 'Terraform Init'
      inputs:
        azureSubscription: $(azureSubscription)
        scriptType: 'bash'
        scriptLocation: 'inlineScript'
        workingDirectory: '$(System.DefaultWorkingDirectory)/terraform'
        inlineScript: |
          terraform init -reconfigure
    
    - task: AzureCLI@2
      displayName: 'Terraform Plan'
      inputs:
        azureSubscription: $(azureSubscription)
        scriptType: 'bash'
        scriptLocation: 'inlineScript'
        workingDirectory: '$(System.DefaultWorkingDirectory)/terraform'
        inlineScript: |
          terraform plan -out=tfplan
    
    - task: AzureCLI@2
      displayName: 'Terraform Apply'
      inputs:
        azureSubscription: $(azureSubscription)
        scriptType: 'bash'
        scriptLocation: 'inlineScript'
        workingDirectory: '$(System.DefaultWorkingDirectory)/terraform'
        inlineScript: |
          terraform apply -auto-approve tfplan
```

3. **Update `terraform/terraform.tfvars`:**
   - Navigate to `terraform` folder
   - Click `terraform.tfvars`
   - Click **Edit**
   - Change line with `aks_vm_size`:

```hcl
aks_vm_size = "Standard_B2s"  # Changed from Standard_D2s_v5
```

4. **Disable backend.tf:**
   - Navigate to `terraform/backend.tf`
   - Click **⋯** (three dots) → **Rename**
   - Rename to: `backend.tf.disabled`
   - Commit

5. **Run the pipeline** → Should succeed now! ✅

## Why This Happens

The pipeline in Azure DevOps reads code from **Azure Repos** or **GitHub**, not from your local machine. Changes must be committed and pushed to the repository for the pipeline to use them.

```mermaid
graph LR
    A[Your Local PC] -->|Need to Push| B[Azure Repos/GitHub]
    B -->|Pipeline Reads| C[Azure DevOps Pipeline]
    C --> D[Builds & Deploys]
```

## Quick Test

After uploading/pushing changes:

1. **Go to Pipelines** in Azure DevOps
2. **Run** the pipeline
3. **Watch the Terraform Deploy Infrastructure stage**
4. ✅ Should see: `terraform init -reconfigure` (no backend errors)
5. ✅ Should see: `terraform plan -out=tfplan` (creates plan file)
6. ✅ Should see: `terraform apply -auto-approve tfplan` (applies successfully)

## Verification Checklist

Before running pipeline, verify in Azure Repos:

- [ ] `azure-pipelines.yml` has `AzureCLI@2` tasks (not `TerraformTaskV4@4`)
- [ ] `terraform/terraform.tfvars` has `aks_vm_size = "Standard_B2s"`
- [ ] `terraform/backend.tf.disabled` exists (or `backend.tf` is deleted)
- [ ] No `TerraformTaskV4` tasks with backend configuration

## After Pipeline Succeeds

You should see:

✅ **Build** stage: Docker image built and pushed to ACR  
✅ **Infrastructure** stage: AKS cluster created with Standard_B2s VMs  
✅ **Deploy** stage: FastAPI app deployed to AKS  
✅ **Monitoring** stage: Prometheus & Grafana deployed  

Then access your app:

```powershell
az aks get-credentials --resource-group fastapi-aks-rg --name fastapi-aks

# Get application URL
kubectl get svc fastapi -n fastapi
```

---

**Recommendation:** Use **Option 3** (manual edit in Azure DevOps UI) for the quickest fix!

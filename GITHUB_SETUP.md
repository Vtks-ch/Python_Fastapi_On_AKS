# GitHub to Azure DevOps Integration Setup

This guide explains how to set up automatic deployments from GitHub to AKS using Azure DevOps pipelines.

## 🎯 Overview

When you push code to GitHub, Azure DevOps will automatically:
1. ✅ Build Docker image
2. ✅ Push to Azure Container Registry (fastapiacr3643)
3. ✅ Deploy infrastructure with Terraform
4. ✅ Deploy FastAPI application to AKS
5. ✅ Deploy monitoring stack (optional)

**No PowerShell scripts required!** Everything uses native Azure DevOps tasks.

## 📋 Prerequisites

- ✅ GitHub repository with your code
- ✅ Azure DevOps organization and project
- ✅ Self-hosted agent pool named "Default" (or update pipeline to use Microsoft-hosted)
- ✅ Existing Azure resources:
  - Resource Group: `fastapi-aks-rg`
  - Container Registry: `fastapiacr3643`

## 🚀 Setup Steps

### Step 1: Push Code to GitHub

If you haven't already, create a GitHub repository and push your code:

```bash
cd "d:\ROR\Devops-ROR\Azure Devops With AKS Cluster\Python-Fastapi on AKS\Python_Fastapi_On_AKS_Feb\Python_Fastapi_On_AKS-main"

# Initialize git (if not already)
git init

# Add all files
git add .

# Commit
git commit -m "Initial commit: FastAPI on AKS"

# Add your GitHub repository as remote
git remote add origin https://github.com/YOUR-USERNAME/YOUR-REPO.git

# Push to GitHub
git push -u origin main
```

### Step 2: Import Existing Resources to Terraform

Before running the pipeline, import your existing Azure resources:

```bash
cd terraform

# Initialize Terraform
terraform init -reconfigure

# Import Resource Group
terraform import azurerm_resource_group.rg "/subscriptions/YOUR-SUBSCRIPTION-ID/resourceGroups/fastapi-aks-rg"

# Import Container Registry
terraform import azurerm_container_registry.acr "/subscriptions/YOUR-SUBSCRIPTION-ID/resourceGroups/fastapi-aks-rg/providers/Microsoft.ContainerRegistry/registries/fastapiacr3643"

# Verify - should show AKS will be created, but RG and ACR exist
terraform plan
```

**Get your subscription ID:**
```bash
az account show --query id -o tsv
```

### Step 3: Create GitHub Service Connection in Azure DevOps

1. **Go to Azure DevOps** → Your Project → **Project Settings**
2. Click **Service connections** (under Pipelines)
3. Click **New service connection**
4. Select **GitHub**
5. Choose authentication method:
   - **OAuth** (recommended) - Click "Authorize" to connect
   - **Personal Access Token** - Use GitHub PAT

6. Configure:
   - **Connection name**: `GitHub-Connection` (or your preferred name)
   - Check **Grant access permission to all pipelines**
7. Click **Save**

### Step 4: Create Azure Service Connection

1. In **Service connections**, click **New service connection**
2. Select **Azure Resource Manager**
3. Choose **Service principal (automatic)**
4. Configure:
   - **Scope level**: Subscription
   - **Subscription**: Select your Azure subscription
   - **Resource group**: Leave empty
   - **Service connection name**: `Azure-FastAPI-Connection`
5. Check **Grant access permission to all pipelines**
6. Click **Save**

### Step 5: Create ACR Service Connection

1. Click **New service connection**
2. Select **Docker Registry**
3. Choose **Azure Container Registry**
4. Configure:
   - **Azure subscription**: Select your subscription
   - **Azure container registry**: `fastapiacr3643`
   - **Service connection name**: `FastAPI-ACR-Connection`
5. Check **Grant access permission to all pipelines**
6. Click **Save**

### Step 6: Update Pipeline Variables

Edit `azure-pipelines.yml` and update these values:

```yaml
variables:
  azureSubscription: 'Azure-FastAPI-Connection'      # Your Azure connection name from Step 4
  acrServiceConnection: 'FastAPI-ACR-Connection'     # Your ACR connection name from Step 5
```

If using GitHub (update in resources section):
```yaml
resources:
  repositories:
  - repository: self
    type: github
    connection: 'GitHub-Connection'                  # Your GitHub connection name from Step 3
    name: 'YOUR-USERNAME/YOUR-REPO'                  # Your GitHub repo
```

### Step 7: Create Pipeline in Azure DevOps

1. **Go to Pipelines** → **New pipeline**
2. Select **GitHub** as your code source
3. Select your repository
4. Select **Existing Azure Pipelines YAML file**
5. Branch: `main` (or your default branch)
6. Path: `/azure-pipelines.yml`
7. Click **Continue**
8. Review the pipeline
9. Click **Run**

### Step 8: Create Environment (for Deployment Approvals)

1. **Go to Pipelines** → **Environments**
2. Click **New environment**
3. Name: `fastapi-production`
4. Resource: None (Kubernetes resources will be added automatically)
5. Click **Create**

**Optional: Add Approvals**
- In the environment, click **⋮** → **Approvals and checks**
- Add **Approvals** to require manual approval before deploying

## 🔄 How It Works

### Automatic Trigger

The pipeline triggers automatically when you push to GitHub:

```bash
# Make changes to your code
git add .
git commit -m "Updated FastAPI application"
git push origin main

# Pipeline starts automatically! 🚀
```

### Pipeline Stages

**Stage 1: Build** (2-3 minutes)
- Builds Docker image from `app/Dockerfile`
- Tags with build ID and "latest"
- Pushes to ACR (`fastapiacr3643.azurecr.io`)

**Stage 2: Infrastructure** (5-10 minutes)
- Runs Terraform to deploy/update AKS
- Uses existing Resource Group and ACR
- Creates AKS cluster if it doesn't exist

**Stage 3: Deploy** (3-5 minutes)
- Gets AKS credentials
- Deploys FastAPI using Helm chart
- Updates to use the newly built image
- Verifies pods are running

**Stage 4: Monitoring** (3-5 minutes, optional)
- Deploys Prometheus + Grafana
- Provides observability for your application

**Total Time:** ~15-25 minutes for full deployment

## 🎛️ Pipeline Configuration

### Using Microsoft-Hosted Agents

If you want to use Microsoft-hosted agents instead of self-hosted:

```yaml
pool:
  vmImage: 'ubuntu-latest'  # Instead of 'name: Default'
```

### Environment-Specific Deployments

To deploy to different environments (dev, staging, prod):

```yaml
variables:
  - group: 'dev-variables'  # Variable group in Azure DevOps

stages:
- stage: DeployDev
  condition: eq(variables['Build.SourceBranch'], 'refs/heads/develop')
  # ... deploy to dev

- stage: DeployProd
  condition: eq(variables['Build.SourceBranch'], 'refs/heads/main')
  # ... deploy to production
```

### Manual Approval Gates

Add approvals in the Environment settings to require manual approval before production deployment.

## 🧪 Testing the Setup

### Test 1: Trigger Pipeline

```bash
# Make a small change
echo "# Test change" >> README.md
git add README.md
git commit -m "Test pipeline trigger"
git push origin main

# Check Azure DevOps - pipeline should start automatically
```

### Test 2: Verify Deployment

After pipeline completes:

```bash
# Get AKS credentials
az aks get-credentials --resource-group fastapi-aks-rg --name fastapi-aks --overwrite-existing

# Check pods
kubectl get pods -n fastapi

# Check services
kubectl get svc -n fastapi

# Get application URL
kubectl get svc fastapi -n fastapi -o jsonpath='{.status.loadBalancer.ingress[0].ip}'
```

## 🆘 Troubleshooting

### Pipeline Not Triggering

**Issue:** Pipeline doesn't run when you push to GitHub

**Solution:**
1. Check GitHub service connection is configured
2. Verify webhook exists in GitHub repo settings
3. Check trigger branches in pipeline YAML match your branch name
4. Ensure pipeline has permissions to access GitHub

### Terraform Backend Error

**Issue:** Terraform backend initialization fails

**Solution:**
The pipeline uses Azure Storage for Terraform state. Either:

**Option 1: Remove backend** (for simple setups)
Delete or comment out `backend.tf` file

**Option 2: Create storage account**
```bash
az storage account create \
  --name tfstate$(az account show --query id -o tsv | cut -c1-8) \
  --resource-group fastapi-aks-rg \
  --location "East US" \
  --sku Standard_LRS

az storage container create \
  --name tfstate \
  --account-name tfstate...
```

### ACR Permission Denied

**Issue:** Cannot push to ACR

**Solution:**
```bash
# Enable admin user
az acr update --name fastapiacr3643 --admin-enabled true

# Or assign AcrPush role to service principal
az role assignment create \
  --assignee YOUR-SERVICE-PRINCIPAL-ID \
  --role AcrPush \
  --scope /subscriptions/YOUR-SUB-ID/resourceGroups/fastapi-aks-rg/providers/Microsoft.ContainerRegistry/registries/fastapiacr3643
```

### AKS Connection Failed

**Issue:** Cannot connect to AKS cluster

**Solution:**
Ensure the Azure service connection has appropriate permissions:
```bash
# Assign Contributor role at subscription level
az role assignment create \
  --assignee YOUR-SERVICE-PRINCIPAL-ID \
  --role Contributor \
  --scope /subscriptions/YOUR-SUBSCRIPTION-ID
```

## 📊 Monitoring Pipeline Runs

### View Pipeline History

1. Go to **Pipelines** → Select your pipeline
2. See all runs with status
3. Click on a run to see detailed logs
4. Each stage shows duration and status

### Set Up Notifications

1. Go to **Project settings** → **Notifications**
2. Click **New subscription**
3. Select triggers (build completed, failed, etc.)
4. Choose notification method (email, Teams, etc.)

## 🎉 Success Criteria

After setup, you should have:

✅ Code pushed to GitHub  
✅ Azure DevOps pipeline triggered automatically  
✅ Docker image built and pushed to ACR  
✅ AKS cluster deployed via Terraform  
✅ FastAPI application running on AKS  
✅ Monitoring stack deployed  
✅ Application accessible via LoadBalancer IP  

## 🔄 Daily Workflow

Your new development workflow:

1. **Code** → Make changes locally
2. **Commit** → `git commit -m "Your changes"`
3. **Push** → `git push origin main`
4. **☕ Relax** → Pipeline handles everything automatically!
5. **Verify** → Check application after deployment

---

**Questions?** Check the troubleshooting section or review pipeline logs in Azure DevOps.

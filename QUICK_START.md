# FastAPI on AKS - Quick Start Guide

This guide will help you quickly deploy your Python FastAPI application on Azure Kubernetes Service (AKS) using your existing Azure resources and Azure DevOps pipelines.

## 🎯 Overview

You have existing Azure resources (Resource Group and Container Registry) that need to be imported into Terraform, then deploy a FastAPI application to a new AKS cluster via Azure DevOps pipeline.

## 📋 Prerequisites

- ✅ Azure subscription with existing Resource Group and Container Registry
- ✅ Azure DevOps organization and project
- ✅ Self-hosted Azure DevOps agent configured
- ✅ Terraform installed (v1.0+)
- ✅ Azure CLI installed and authenticated
- ✅ kubectl installed

## 🚀 Quick Start Steps

### Step 1: Configure Your Environment (5 minutes)

1. **Copy and edit the Terraform variables file:**

```powershell
cd "d:\ROR\Devops-ROR\Azure Devops With AKS Cluster\Python-Fastapi on AKS\Python_Fastapi_On_AKS_Feb\Python_Fastapi_On_AKS-main\terraform"

# Copy the example file
Copy-Item terraform.tfvars.example terraform.tfvars

# Edit the file with your actual values
notepad terraform.tfvars
```

2. **Update these values in `terraform.tfvars`:**
   - `resource_group_name` - Your existing resource group name
   - `acr_name` - Your existing container registry name  
   - `location` - Your Azure region (e.g., "East US")

### Step 2: Import Existing Resources (10 minutes)

Follow the [IMPORT_GUIDE.md](terraform/IMPORT_GUIDE.md) to import your existing Azure resources into Terraform state.

**Quick commands:**

```powershell
cd terraform

# Initialize Terraform
terraform init -reconfigure

# Get your resource IDs
$rgId = az group show --name "YOUR-RG-NAME" --query id -o tsv
$acrId = az acr show --name "YOUR-ACR-NAME" --resource-group "YOUR-RG-NAME" --query id -o tsv

# Import resources
terraform import azurerm_resource_group.rg $rgId
terraform import azurerm_container_registry.acr $acrId

# Verify - should show no destructive changes
terraform plan
```

### Step 3: Set Up Azure DevOps (10 minutes)

Follow the [AZURE_DEVOPS_SETUP.md](AZURE_DEVOPS_SETUP.md) to configure service connections.

**Quick steps:**

1. **Create Azure Service Connection:**
   - Azure DevOps → Project Settings → Service connections
   - New service connection → Azure Resource Manager
   - Name it (e.g., `Azure-FastAPI-Connection`)

2. **Create ACR Service Connection:**
   - New service connection → Docker Registry
   - Select your Azure Container Registry
   - Name it (e.g., `FastAPI-ACR-Connection`)

3. **Update pipeline variables:**
   
   Edit `azure-devops/azure-pipelines.yml`:
   ```yaml
   variables:
     AZURE_SUBSCRIPTION: 'YOUR-AZURE-CONNECTION-NAME'
     ACR_SERVICE_CONNECTION: 'YOUR-ACR-CONNECTION-NAME'
   ```

### Step 4: Create and Run Pipeline (5 minutes)

1. **Create pipeline in Azure DevOps:**
   - Pipelines → New pipeline
   - Select your repository
   - Existing Azure Pipelines YAML file
   - Path: `/azure-devops/azure-pipelines.yml`

2. **Run the pipeline:**
   - Click "Run"
   - Monitor the execution

The pipeline will:
- ✅ Build and push Docker image to ACR
- ✅ Deploy AKS cluster using Terraform
- ✅ Deploy FastAPI application via Helm
- ✅ Deploy monitoring stack (Prometheus + Grafana)

### Step 5: Verify Deployment (5 minutes)

```powershell
# Get AKS credentials
az aks get-credentials --resource-group fastapi-aks-rg --name fastapi-aks --overwrite-existing

# Check cluster
kubectl get nodes
kubectl get namespaces

# Check FastAPI application
kubectl get pods -n fastapi
kubectl get svc -n fastapi

# Get FastAPI external IP
$fastapiIP = kubectl get svc fastapi -n fastapi -o jsonpath='{.status.loadBalancer.ingress[0].ip}'
Write-Host "FastAPI URL: http://$fastapiIP/docs"

# Check monitoring
kubectl get pods -n monitoring
$grafanaIP = kubectl get svc monitoring-grafana -n monitoring -o jsonpath='{.status.loadBalancer.ingress[0].ip}'
Write-Host "Grafana URL: http://$grafanaIP"
```

## 📁 Project Structure

```
Python_Fastapi_On_AKS-main/
├── app/                          # FastAPI application code
│   ├── Dockerfile
│   └── main.py
├── helm/                         # Helm charts
│   └── fastapi/
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
├── terraform/                    # Infrastructure as Code
│   ├── variables.tf             # ✨ Updated - Variables definitions
│   ├── terraform.tfvars.example # ✨ New - Example values
│   ├── aks.tf                   # ✨ Updated - AKS cluster config
│   ├── acr.tf                   # ✨ Updated - Container registry
│   ├── providers.tf             # ✨ Fixed - Provider configuration
│   ├── outputs.tf               # ✨ New - Output values
│   ├── helm-infra.tf            # Monitoring stack
│   ├── helm-app.tf              # FastAPI deployment
│   ├── backend.tf               # State backend
│   └── IMPORT_GUIDE.md          # ✨ New - Import guide
├── azure-devops/
│   └── azure-pipelines.yml      # ✨ Updated - CI/CD pipeline
├── AZURE_DEVOPS_SETUP.md        # ✨ New - DevOps setup guide
└── README.md
```

## 🔧 What Was Fixed

### 1. **Helm Provider Configuration Error** ✅
- **Before:** Provider tried to use `~/.kube/config` before AKS existed
- **After:** Provider dynamically connects to AKS using cluster credentials

### 2. **Hardcoded Values** ✅
- **Before:** All values hardcoded in Terraform files
- **After:** Flexible variables with `terraform.tfvars`

### 3. **Pipeline Execution Order** ✅
- **Before:** Tried to get AKS credentials before creating cluster
- **After:** Creates cluster first, then gets credentials

### 4. **Resource Import Support** ✅
- **Before:** No way to import existing resources
- **After:** Lifecycle blocks and import guide added

## 📚 Additional Documentation

- **[IMPORT_GUIDE.md](terraform/IMPORT_GUIDE.md)** - Detailed steps for importing existing Azure resources
- **[AZURE_DEVOPS_SETUP.md](AZURE_DEVOPS_SETUP.md)** - Complete Azure DevOps configuration guide

## ⚠️ Important Notes

1. **Existing Resources:** Your existing Resource Group and Container Registry will NOT be deleted. They're imported into Terraform state.

2. **AKS Creation:** A new AKS cluster will be created if it doesn't exist.

3. **Service Connections:** You MUST update the service connection names in the pipeline YAML before running.

4. **Self-Hosted Agent:** The pipeline uses a self-hosted agent pool named "Default". Update if your pool name is different.

## 🆘 Troubleshooting

### "Invalid provider configuration" error
✅ **Fixed!** The `providers.tf` has been updated to connect to AKS dynamically.

### "Resource already exists" error
You need to import the existing resource first. See [IMPORT_GUIDE.md](terraform/IMPORT_GUIDE.md).

### Pipeline fails at Docker build
- Verify ACR service connection is configured
- Ensure ACR admin is enabled: `az acr update --name YOUR-ACR --admin-enabled true`

### Pipeline fails at Terraform
- Ensure resources are imported first
- Check service connection has proper permissions
- Review `terraform.tfvars` values match your actual resources

### Pods not starting
```powershell
kubectl get pods -n fastapi
kubectl logs -n fastapi <pod-name>
kubectl describe pod -n fastapi <pod-name>
```

## 🎉 Success Criteria

After successful deployment, you should have:

- ✅ AKS cluster running with 2 nodes
- ✅ FastAPI application accessible via LoadBalancer IP
- ✅ Prometheus monitoring stack running
- ✅ Grafana dashboard accessible
- ✅ All resources managed by Terraform
- ✅ CI/CD pipeline ready for future deployments

## 🔄 Next Steps

1. **Test the application:** Access FastAPI docs at `/docs` endpoint
2. **Check monitoring:** Access Grafana dashboard
3. **Customize deployment:** Modify Helm values for your needs
4. **Set up domain:** Configure ingress with your domain name
5. **Enable HTTPS:** Add cert-manager and TLS certificates

## 💡 Tips

- Always run `terraform plan` before `terraform apply` to review changes
- Keep `terraform.tfvars` in `.gitignore` (contains sensitive data)
- Use Azure Key Vault for secrets management
- Set up branch policies for production deployments
- Monitor costs in Azure Cost Management

---

**Need Help?** Check the detailed guides or review the implementation plan.

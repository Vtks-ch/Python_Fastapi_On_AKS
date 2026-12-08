# Azure DevOps Setup Guide

This guide explains how to set up Azure DevOps service connections and run the pipeline for deploying FastAPI on AKS.

## Prerequisites

- Azure subscription with appropriate permissions
- Azure DevOps organization and project
- Self-hosted Azure DevOps agent (configured as "Default" pool)
- Existing Azure resources (Resource Group and Container Registry)

## Step 1: Create Azure Service Connection

### Option A: Using Azure Portal

1. In Azure DevOps, go to **Project Settings** → **Service connections**
2. Click **New service connection**
3. Select **Azure Resource Manager**
4. Choose **Service principal (automatic)**
5. Configure:
   - **Scope level**: Subscription
   - **Subscription**: Select your Azure subscription
   - **Resource group**: Leave empty (subscription level)
   - **Service connection name**: `AZURE-SERVICE-CONNECTION` (or choose your own name)
6. Check **Grant access permission to all pipelines**
7. Click **Save**

### Option B: Using Existing Service Principal

If you already have a service principal:

1. Click **New service connection** → **Azure Resource Manager**
2. Choose **Service principal (manual)**
3. Fill in:
   - **Subscription ID**: Your Azure subscription ID
   - **Subscription Name**: Your subscription name
   - **Service Principal Id**: Your service principal application ID
   - **Service Principal Key**: Your service principal secret
   - **Tenant ID**: Your Azure AD tenant ID
4. Verify and save

## Step 2: Create ACR Service Connection

### Option A: Using Azure Portal

1. In Azure DevOps, go to **Project Settings** → **Service connections**
2. Click **New service connection**
3. Select **Docker Registry**
4. Choose **Azure Container Registry**
5. Configure:
   - **Azure subscription**: Select your subscription
   - **Azure container registry**: Select your ACR (e.g., `fastapiacr3643`)
   - **Service connection name**: `ACR-SERVICE-CONNECTION` (or choose your own name)
6. Check **Grant access permission to all pipelines**
7. Click **Save**

### Option B: Using Admin Credentials

If you enabled admin access on your ACR:

1. Get ACR admin credentials:
   ```powershell
   az acr credential show --name fastapiacr3643 --resource-group fastapi-aks-rg
   ```
2. In Azure DevOps:
   - Select **Docker Registry** → **Others**
   - **Docker Registry URL**: `https://fastapiacr3643.azurecr.io`
   - **Docker ID**: username from step 1
   - **Docker Password**: password from step 1
   - **Service connection name**: `ACR-SERVICE-CONNECTION`

## Step 3: Update Pipeline Variables

Update the service connection names in `azure-pipelines.yml`:

```yaml
variables:
  AZURE_SUBSCRIPTION: 'YOUR-ACTUAL-SERVICE-CONNECTION-NAME'
  ACR_SERVICE_CONNECTION: 'YOUR-ACTUAL-ACR-CONNECTION-NAME'
```

Replace:
- `YOUR-ACTUAL-SERVICE-CONNECTION-NAME` with the name from Step 1
- `YOUR-ACTUAL-ACR-CONNECTION-NAME` with the name from Step 2

## Step 4: Import Existing Resources

Before running the pipeline, you need to import your existing Azure resources. Follow the `IMPORT_GUIDE.md` instructions.

Quick summary:
```powershell
cd terraform
Copy-Item terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

# Initialize Terraform
terraform init -reconfigure

# Import Resource Group
terraform import azurerm_resource_group.rg "/subscriptions/YOUR-SUB-ID/resourceGroups/YOUR-RG-NAME"

# Import ACR
terraform import azurerm_container_registry.acr "/subscriptions/YOUR-SUB-ID/resourceGroups/YOUR-RG-NAME/providers/Microsoft.ContainerRegistry/registries/YOUR-ACR-NAME"

# Verify
terraform plan
```

## Step 5: Create and Run Pipeline

### Create Pipeline

1. In Azure DevOps, go to **Pipelines** → **New pipeline**
2. Select your repository source (Azure Repos Git, GitHub, etc.)
3. Select **Existing Azure Pipelines YAML file**
4. Choose the path: `/azure-devops/azure-pipelines.yml`
5. Click **Continue**
6. Review the pipeline
7. Click **Run**

### Monitor Pipeline Execution

The pipeline will execute these stages:

1. **Checkout** - Get the source code
2. **Build and Push FastAPI Image** - Build Docker image and push to ACR
3. **Terraform Deploy Infrastructure** - Deploy/update AKS cluster
4. **Configure kubectl Access** - Set up access to the AKS cluster
5. **Verify FastAPI Deployment** - Check deployment status

## Step 6: Verify Deployment

After the pipeline completes successfully:

### Check AKS Cluster

```powershell
az aks get-credentials --resource-group fastapi-aks-rg --name fastapi-aks --overwrite-existing
kubectl get nodes
kubectl get namespaces
```

### Check FastAPI Application

```powershell
kubectl get pods -n fastapi
kubectl get svc -n fastapi
```

Get the external IP:
```powershell
kubectl get svc -n fastapi -o wide
```

Test the FastAPI application:
```powershell
$externalIP = kubectl get svc fastapi -n fastapi -o jsonpath='{.status.loadBalancer.ingress[0].ip}'
curl "http://$externalIP/docs"
```

### Check Monitoring Stack

```powershell
kubectl get pods -n monitoring
kubectl get svc -n monitoring
```

Get Grafana external IP:
```powershell
$grafanaIP = kubectl get svc monitoring-grafana -n monitoring -o jsonpath='{.status.loadBalancer.ingress[0].ip}'
Write-Host "Grafana URL: http://$grafanaIP"
```

Default Grafana credentials:
- Username: `admin`
- Password: `prom-operator` (or get from secret)

## Troubleshooting

### Pipeline Fails at Docker Build

- Verify ACR service connection is configured correctly
- Check that ACR admin is enabled: `az acr update --name fastapiacr3643 --admin-enabled true`

### Pipeline Fails at Terraform

- Ensure resources are imported first (see Step 4)
- Check service connection has proper permissions
- Review Terraform error messages in pipeline logs

### Pods Not Starting

- Check pod logs: `kubectl logs -n fastapi <pod-name>`
- Check events: `kubectl get events -n fastapi`
- Verify image was pushed: `az acr repository list --name fastapiacr3643`

### Can't Access Application

- Check if LoadBalancer service got external IP: `kubectl get svc -n fastapi`
- Check Network Security Group rules allow traffic
- Verify pods are running: `kubectl get pods -n fastapi`

## Next Steps

1. **Set up CI/CD triggers** - Configure automatic deployments on code changes
2. **Add environment-specific configurations** - Create dev, staging, prod pipelines
3. **Configure monitoring alerts** - Set up alerts in Grafana/Azure Monitor
4. **Implement security scanning** - Add container scanning in pipeline
5. **Set up backup and disaster recovery** - Configure AKS backup

## Useful Commands

### View Pipeline Logs
```powershell
# Get recent pipeline runs
az pipelines runs list --project YourProject --org https://dev.azure.com/YourOrg

# Show specific run
az pipelines runs show --id <run-id> --project YourProject --org https://dev.azure.com/YourOrg
```

### Manually Deploy Helm Chart
```powershell
helm upgrade --install fastapi ./helm/fastapi --namespace fastapi --create-namespace
```

### Force Pipeline Re-run
Just push a new commit or manually trigger the pipeline in Azure DevOps UI.

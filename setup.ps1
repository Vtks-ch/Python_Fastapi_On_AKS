# FastAPI on AKS - Setup Helper Script
# This script helps automate the setup process

param(
    [Parameter(Mandatory = $false)]
    [string]$ResourceGroupName,
    
    [Parameter(Mandatory = $false)]
    [string]$AcrName,
    
    [Parameter(Mandatory = $false)]
    [string]$Location = "East US"
)

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "FastAPI on AKS - Setup Helper" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Change to terraform directory
$terraformDir = Join-Path $PSScriptRoot "terraform"
Set-Location $terraformDir

Write-Host "Current directory: $terraformDir`n" -ForegroundColor Yellow

# Step 1: Check prerequisites
Write-Host "[Step 1/6] Checking prerequisites..." -ForegroundColor Green

# Check Terraform
try {
    $tfVersion = terraform -version
    Write-Host "✅ Terraform installed: $($tfVersion[0])" -ForegroundColor Green
}
catch {
    Write-Host "❌ Terraform not found. Please install Terraform first." -ForegroundColor Red
    Write-Host "   Download from: https://www.terraform.io/downloads" -ForegroundColor Yellow
    exit 1
}

# Check Azure CLI
try {
    $azVersion = az version --query '\"azure-cli\"' -o tsv
    Write-Host "✅ Azure CLI installed: $azVersion" -ForegroundColor Green
}
catch {
    Write-Host "❌ Azure CLI not found. Please install Azure CLI first." -ForegroundColor Red
    Write-Host "   Download from: https://aka.ms/installazurecliwindows" -ForegroundColor Yellow
    exit 1
}

# Check kubectl
try {
    $null = kubectl version --client --short 2>$null
    Write-Host "✅ kubectl installed" -ForegroundColor Green
}
catch {
    Write-Host "⚠️  kubectl not found. Will be needed later for verification." -ForegroundColor Yellow
}

# Check Azure login
Write-Host "`nChecking Azure login status..." -ForegroundColor Cyan
try {
    $account = az account show 2>$null | ConvertFrom-Json
    if ($account) {
        Write-Host "✅ Logged in to Azure" -ForegroundColor Green
        Write-Host "   Subscription: $($account.name)" -ForegroundColor Gray
        Write-Host "   Subscription ID: $($account.id)" -ForegroundColor Gray
    }
}
catch {
    Write-Host "❌ Not logged in to Azure. Logging in..." -ForegroundColor Yellow
    az login
}

Write-Host ""

# Step 2: Get resource information
Write-Host "[Step 2/6] Getting resource information..." -ForegroundColor Green

if (-not $ResourceGroupName) {
    Write-Host "`nAvailable Resource Groups:" -ForegroundColor Cyan
    az group list --query "[].{Name:name, Location:location}" -o table
    
    Write-Host ""
    $ResourceGroupName = Read-Host "Enter your existing Resource Group name"
}

if (-not $AcrName) {
    Write-Host "`nLooking for Container Registries in resource group: $ResourceGroupName" -ForegroundColor Cyan
    $acrs = az acr list --resource-group $ResourceGroupName --query "[].name" -o json | ConvertFrom-Json
    
    if ($acrs -and $acrs.Count -gt 0) {
        Write-Host "Found ACRs:" -ForegroundColor Green
        $acrs | ForEach-Object { Write-Host "  - $_" -ForegroundColor Gray }
        Write-Host ""
        $AcrName = Read-Host "Enter your Container Registry name"
    }
    else {
        Write-Host "No ACR found in resource group. Please enter the ACR name:" -ForegroundColor Yellow
        $AcrName = Read-Host "ACR Name"
    }
}

# Get location from RG
$rgInfo = az group show --name $ResourceGroupName 2>$null | ConvertFrom-Json
if ($rgInfo) {
    $Location = $rgInfo.location
    Write-Host "`n✅ Resource Group found: $ResourceGroupName in $Location" -ForegroundColor Green
}
else {
    Write-Host "`n❌ Resource Group not found: $ResourceGroupName" -ForegroundColor Red
    exit 1
}

# Verify ACR exists
$acrInfo = az acr show --name $AcrName --resource-group $ResourceGroupName 2>$null | ConvertFrom-Json
if ($acrInfo) {
    Write-Host "✅ Container Registry found: $AcrName" -ForegroundColor Green
}
else {
    Write-Host "❌ Container Registry not found: $AcrName" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Step 3: Create terraform.tfvars
Write-Host "[Step 3/6] Creating terraform.tfvars..." -ForegroundColor Green

$tfvarsContent = @"
# Terraform variables for FastAPI on AKS
# Generated on $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")

# Resource Group Configuration
resource_group_name = "$ResourceGroupName"
location            = "$Location"

# Container Registry Configuration
acr_name = "$AcrName"

# AKS Configuration
aks_cluster_name = "fastapi-aks"
aks_dns_prefix   = "fastapi"
aks_node_count   = 2
aks_vm_size      = "Standard_D2s_v5"

# Environment
environment = "dev"

# Tags
tags = {
  Environment = "dev"
  ManagedBy   = "Terraform"
  Project     = "FastAPI-AKS"
  Owner       = "DevOps Team"
}
"@

$tfvarsContent | Out-File -FilePath "terraform.tfvars" -Encoding utf8
Write-Host "✅ Created terraform.tfvars" -ForegroundColor Green

Write-Host ""

# Step 4: Initialize Terraform
Write-Host "[Step 4/6] Initializing Terraform..." -ForegroundColor Green
terraform init -reconfigure

if ($LASTEXITCODE -ne 0) {
    Write-Host "`n❌ Terraform initialization failed!" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Step 5: Import resources
Write-Host "[Step 5/6] Importing existing resources..." -ForegroundColor Green

# Get subscription ID
$subscriptionId = $account.id

# Import Resource Group
Write-Host "`nImporting Resource Group..." -ForegroundColor Cyan
$rgId = "/subscriptions/$subscriptionId/resourceGroups/$ResourceGroupName"
Write-Host "Resource ID: $rgId" -ForegroundColor Gray

terraform import azurerm_resource_group.rg $rgId

if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠️  Resource Group import failed (might already be imported)" -ForegroundColor Yellow
}
else {
    Write-Host "✅ Resource Group imported" -ForegroundColor Green
}

# Import ACR
Write-Host "`nImporting Container Registry..." -ForegroundColor Cyan
$acrId = "/subscriptions/$subscriptionId/resourceGroups/$ResourceGroupName/providers/Microsoft.ContainerRegistry/registries/$AcrName"
Write-Host "Resource ID: $acrId" -ForegroundColor Gray

terraform import azurerm_container_registry.acr $acrId

if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠️  ACR import failed (might already be imported)" -ForegroundColor Yellow
}
else {
    Write-Host "✅ Container Registry imported" -ForegroundColor Green
}

Write-Host ""

# Step 6: Verify with terraform plan
Write-Host "[Step 6/6] Verifying configuration with terraform plan..." -ForegroundColor Green
Write-Host ""

terraform plan

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Setup Complete!" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan

Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "1. Review the terraform plan output above" -ForegroundColor White
Write-Host "   - Should show: Plan: X to add, 0 to destroy" -ForegroundColor Gray
Write-Host "   - ⚠️  If it shows resources to destroy, STOP and review!" -ForegroundColor Red
Write-Host ""
Write-Host "2. Set up Azure DevOps service connections" -ForegroundColor White
Write-Host "   - See AZURE_DEVOPS_SETUP.md for details" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Update azure-devops/azure-pipelines.yml" -ForegroundColor White
Write-Host "   - Set AZURE_SUBSCRIPTION variable" -ForegroundColor Gray
Write-Host "   - Set ACR_SERVICE_CONNECTION variable" -ForegroundColor Gray
Write-Host ""
Write-Host "4. Run the Azure DevOps pipeline" -ForegroundColor White
Write-Host ""
Write-Host "For detailed instructions, see:" -ForegroundColor Cyan
Write-Host "  - QUICK_START.md" -ForegroundColor White
Write-Host "  - AZURE_DEVOPS_SETUP.md" -ForegroundColor White
Write-Host "  - terraform/IMPORT_GUIDE.md" -ForegroundColor White
Write-Host ""

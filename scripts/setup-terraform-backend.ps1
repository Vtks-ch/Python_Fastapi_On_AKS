# Setup Terraform Backend Storage in Azure
# This script creates the storage account and container for Terraform state

param(
    [Parameter(Mandatory=$false)]
    [string]$ResourceGroupName = "fastapi-aks-rg",
    
    [Parameter(Mandatory=$false)]
    [string]$StorageAccountName = "tfstate3643",
    
    [Parameter(Mandatory=$false)]
    [string]$ContainerName = "tfstate",
    
    [Parameter(Mandatory=$false)]
    [string]$Location = "eastus"
)

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "Terraform Backend Setup Script" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Check if logged in to Azure
Write-Host "Checking Azure login status..." -ForegroundColor Yellow
$account = az account show 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "Not logged in to Azure. Please login..." -ForegroundColor Red
    az login
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Login failed. Exiting." -ForegroundColor Red
        exit 1
    }
}

# Get subscription details
$subscription = az account show | ConvertFrom-Json
Write-Host "✓ Logged in to Azure" -ForegroundColor Green
Write-Host "  Subscription: $($subscription.name)" -ForegroundColor Gray
Write-Host "  Subscription ID: $($subscription.id)" -ForegroundColor Gray
Write-Host ""

# Check if resource group exists
Write-Host "Checking if resource group exists..." -ForegroundColor Yellow
$rgExists = az group exists --name $ResourceGroupName
if ($rgExists -eq "true") {
    Write-Host "✓ Resource group '$ResourceGroupName' already exists" -ForegroundColor Green
} else {
    Write-Host "Creating resource group '$ResourceGroupName'..." -ForegroundColor Yellow
    az group create --name $ResourceGroupName --location $Location
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Resource group created successfully" -ForegroundColor Green
    } else {
        Write-Host "✗ Failed to create resource group" -ForegroundColor Red
        exit 1
    }
}
Write-Host ""

# Check if storage account exists
Write-Host "Checking if storage account exists..." -ForegroundColor Yellow
$saExists = az storage account show --name $StorageAccountName --resource-group $ResourceGroupName 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Storage account '$StorageAccountName' already exists" -ForegroundColor Green
} else {
    Write-Host "Creating storage account '$StorageAccountName'..." -ForegroundColor Yellow
    az storage account create `
        --name $StorageAccountName `
        --resource-group $ResourceGroupName `
        --location $Location `
        --sku Standard_LRS `
        --kind StorageV2 `
        --allow-blob-public-access false `
        --min-tls-version TLS1_2
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Storage account created successfully" -ForegroundColor Green
    } else {
        Write-Host "✗ Failed to create storage account" -ForegroundColor Red
        exit 1
    }
}
Write-Host ""

# Get storage account key
Write-Host "Getting storage account key..." -ForegroundColor Yellow
$storageKey = az storage account keys list `
    --resource-group $ResourceGroupName `
    --account-name $StorageAccountName `
    --query "[0].value" -o tsv

if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Storage account key retrieved" -ForegroundColor Green
} else {
    Write-Host "✗ Failed to get storage account key" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Check if container exists
Write-Host "Checking if blob container exists..." -ForegroundColor Yellow
$containerExists = az storage container exists `
    --name $ContainerName `
    --account-name $StorageAccountName `
    --account-key $storageKey `
    --query "exists" -o tsv

if ($containerExists -eq "true") {
    Write-Host "✓ Container '$ContainerName' already exists" -ForegroundColor Green
} else {
    Write-Host "Creating blob container '$ContainerName'..." -ForegroundColor Yellow
    az storage container create `
        --name $ContainerName `
        --account-name $StorageAccountName `
        --account-key $storageKey `
        --public-access off
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Blob container created successfully" -ForegroundColor Green
    } else {
        Write-Host "✗ Failed to create blob container" -ForegroundColor Red
        exit 1
    }
}
Write-Host ""

# Summary
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "Backend Setup Complete!" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Backend Configuration:" -ForegroundColor White
Write-Host "  Resource Group:    $ResourceGroupName" -ForegroundColor Gray
Write-Host "  Storage Account:   $StorageAccountName" -ForegroundColor Gray
Write-Host "  Container:         $ContainerName" -ForegroundColor Gray
Write-Host "  Subscription ID:   $($subscription.id)" -ForegroundColor Gray
Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "  1. Update providers.tf with backend configuration" -ForegroundColor Gray
Write-Host "  2. Run 'terraform init' to initialize backend" -ForegroundColor Gray
Write-Host "  3. Import existing resources if needed" -ForegroundColor Gray
Write-Host "  4. Update Azure DevOps pipeline" -ForegroundColor Gray
Write-Host ""

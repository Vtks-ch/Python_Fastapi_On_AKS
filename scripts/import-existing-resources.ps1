# Import Existing Azure Resources into Terraform State
# Run this script AFTER configuring the backend and running 'terraform init'

param(
    [Parameter(Mandatory=$false)]
    [string]$SubscriptionId = "",
    
    [Parameter(Mandatory=$false)]
    [string]$ResourceGroupName = "fastapi-aks-rg",
    
    [Parameter(Mandatory=$false)]
    [string]$AcrName = "fastapiacr3643",
    
    [Parameter(Mandatory=$false)]
    [string]$AksName = "fastapi-aks"
)

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "Import Existing Resources to Terraform" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Get subscription ID if not provided
if ([string]::IsNullOrEmpty($SubscriptionId)) {
    Write-Host "Getting current subscription ID..." -ForegroundColor Yellow
    $subscription = az account show | ConvertFrom-Json
    $SubscriptionId = $subscription.id
    Write-Host "✓ Using subscription: $($subscription.name)" -ForegroundColor Green
    Write-Host "  ID: $SubscriptionId" -ForegroundColor Gray
    Write-Host ""
}

# Change to terraform directory
$terraformDir = Join-Path $PSScriptRoot "..\terraform"
if (Test-Path $terraformDir) {
    Set-Location $terraformDir
    Write-Host "✓ Changed to terraform directory" -ForegroundColor Green
    Write-Host ""
} else {
    Write-Host "✗ Terraform directory not found: $terraformDir" -ForegroundColor Red
    exit 1
}

# Check if terraform is initialized
if (-not (Test-Path ".terraform")) {
    Write-Host "✗ Terraform not initialized. Run 'terraform init' first." -ForegroundColor Red
    exit 1
}

Write-Host "Starting resource import process..." -ForegroundColor Yellow
Write-Host ""

# Import Resource Group
Write-Host "[1/3] Importing Resource Group..." -ForegroundColor Cyan
$rgId = "/subscriptions/$SubscriptionId/resourceGroups/$ResourceGroupName"
Write-Host "  Resource ID: $rgId" -ForegroundColor Gray

terraform import azurerm_resource_group.rg $rgId 2>&1 | Out-Null
if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✓ Resource Group imported successfully" -ForegroundColor Green
} elseif ($LASTEXITCODE -eq 1) {
    # Check if error is "already exists in state"
    $output = terraform import azurerm_resource_group.rg $rgId 2>&1 | Out-String
    if ($output -match "already managed|already exists in state") {
        Write-Host "  ⚠ Resource Group already in state, skipping" -ForegroundColor Yellow
    } else {
        Write-Host "  ✗ Failed to import Resource Group" -ForegroundColor Red
        Write-Host "  Error: $output" -ForegroundColor Red
    }
} else {
    Write-Host "  ✗ Failed to import Resource Group" -ForegroundColor Red
}
Write-Host ""

# Import Container Registry
Write-Host "[2/3] Importing Container Registry..." -ForegroundColor Cyan
$acrId = "/subscriptions/$SubscriptionId/resourceGroups/$ResourceGroupName/providers/Microsoft.ContainerRegistry/registries/$AcrName"
Write-Host "  Resource ID: $acrId" -ForegroundColor Gray

terraform import azurerm_container_registry.acr $acrId 2>&1 | Out-Null
if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✓ Container Registry imported successfully" -ForegroundColor Green
} elseif ($LASTEXITCODE -eq 1) {
    $output = terraform import azurerm_container_registry.acr $acrId 2>&1 | Out-String
    if ($output -match "already managed|already exists in state") {
        Write-Host "  ⚠ Container Registry already in state, skipping" -ForegroundColor Yellow
    } else {
        Write-Host "  ✗ Failed to import Container Registry" -ForegroundColor Red
        Write-Host "  Error: $output" -ForegroundColor Red
    }
}
Write-Host ""

# Check if AKS cluster exists
Write-Host "[3/3] Checking for AKS Cluster..." -ForegroundColor Cyan
$aksExists = az aks show --name $AksName --resource-group $ResourceGroupName 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "  AKS cluster found. Importing..." -ForegroundColor Yellow
    $aksId = "/subscriptions/$SubscriptionId/resourceGroups/$ResourceGroupName/providers/Microsoft.ContainerService/managedClusters/$AksName"
    Write-Host "  Resource ID: $aksId" -ForegroundColor Gray
    
    terraform import azurerm_kubernetes_cluster.aks $aksId 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  ✓ AKS Cluster imported successfully" -ForegroundColor Green
    } elseif ($LASTEXITCODE -eq 1) {
        $output = terraform import azurerm_kubernetes_cluster.aks $aksId 2>&1 | Out-String
        if ($output -match "already managed|already exists in state") {
            Write-Host "  ⚠ AKS Cluster already in state, skipping" -ForegroundColor Yellow
        } else {
            Write-Host "  ✗ Failed to import AKS Cluster" -ForegroundColor Red
            Write-Host "  Error: $output" -ForegroundColor Red
        }
    }
} else {
    Write-Host "  ℹ AKS cluster does not exist yet (will be created by Terraform)" -ForegroundColor Cyan
}
Write-Host ""

# Verify import with terraform plan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "Verification" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Running 'terraform plan' to verify import..." -ForegroundColor Yellow
Write-Host ""

terraform plan -no-color

Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "Import Complete!" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Review the plan output above:" -ForegroundColor Yellow
Write-Host "  • Imported resources should show minimal/no changes" -ForegroundColor Gray
Write-Host "  • New resources (like AKS) will show as additions" -ForegroundColor Gray
Write-Host "  • There should be 0 resources to destroy" -ForegroundColor Gray
Write-Host ""
Write-Host "If everything looks correct, you can:" -ForegroundColor Yellow
Write-Host "  1. Push changes to GitHub" -ForegroundColor Gray
Write-Host "  2. Let Azure DevOps pipeline deploy" -ForegroundColor Gray
Write-Host ""

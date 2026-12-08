# Python FastAPI on Azure Kubernetes Service (AKS)

Deploy a Python FastAPI application on Azure Kubernetes Service with complete CI/CD pipeline using Azure DevOps and Terraform.

## 🚀 Quick Start

**New to this project?** Start here: **[QUICK_START.md](QUICK_START.md)**

This guide will take you from setup to deployment in ~35 minutes!

## 📚 Documentation

| Guide | Purpose | When to Use |
|-------|---------|-------------|
| **[QUICK_START.md](QUICK_START.md)** | Overview and 5-step deployment process | Start here! |
| **[terraform/IMPORT_GUIDE.md](terraform/IMPORT_GUIDE.md)** | Import existing Azure resources | If you have existing RG/ACR |
| **[AZURE_DEVOPS_SETUP.md](AZURE_DEVOPS_SETUP.md)** | Configure Azure DevOps | Setting up the pipeline |

## 🎯 What This Project Does

- ✅ **Infrastructure as Code** - Terraform manages all Azure resources
- ✅ **Container Registry** - Use your existing ACR or create new one
- ✅ **Kubernetes Cluster** - Deploys AKS with configurable node pool
- ✅ **FastAPI Application** - Python web app deployed via Helm
- ✅ **Monitoring Stack** - Prometheus + Grafana for observability
- ✅ **CI/CD Pipeline** - Azure DevOps automated deployment

## 🛠️ Prerequisites

- Azure subscription with existing Resource Group and Container Registry
- Azure DevOps organization and project
- Self-hosted Azure DevOps agent (or hosted agent with parallelism)
- Terraform v1.0+
- Azure CLI
- kubectl

## ⚡ Fastest Path to Deployment

### Option 1: Automated Setup Script (Recommended)

```powershell
cd "d:\ROR\Devops-ROR\Azure Devops With AKS Cluster\Python-Fastapi on AKS\Python_Fastapi_On_AKS_Feb\Python_Fastapi_On_AKS-main"

# Run the setup script
.\setup.ps1
```

The script will:
- ✅ Check prerequisites
- ✅ List your Azure resources
- ✅ Create terraform.tfvars automatically
- ✅ Import existing resources
- ✅ Verify configuration

### Option 2: Manual Setup

Follow the step-by-step guide in [QUICK_START.md](QUICK_START.md).

## 📁 Project Structure

```
Python_Fastapi_On_AKS-main/
├── app/                          # FastAPI application
│   ├── Dockerfile
│   └── main.py
├── helm/                         # Helm charts
│   └── fastapi/
├── terraform/                    # Infrastructure as Code
│   ├── variables.tf             # Variable definitions
│   ├── terraform.tfvars.example # Configuration template
│   ├── aks.tf                   # AKS cluster
│   ├── acr.tf                   # Container registry
│   ├── providers.tf             # Provider configuration
│   ├── outputs.tf               # Output values
│   ├── helm-infra.tf            # Monitoring stack
│   ├── helm-app.tf              # FastAPI deployment
│   └── IMPORT_GUIDE.md          # Import documentation
├── azure-devops/
│   └── azure-pipelines.yml      # CI/CD pipeline
├── setup.ps1                    # Automated setup script
├── QUICK_START.md               # Quick start guide
├── AZURE_DEVOPS_SETUP.md        # DevOps setup guide
└── README.md                    # This file
```

## 🎓 Learning Path

1. **First Time User?** → [QUICK_START.md](QUICK_START.md)
2. **Need to Import Resources?** → [terraform/IMPORT_GUIDE.md](terraform/IMPORT_GUIDE.md)
3. **Setting up Pipeline?** → [AZURE_DEVOPS_SETUP.md](AZURE_DEVOPS_SETUP.md)
4. **Want Automation?** → Run `.\setup.ps1`

## ✨ Recent Updates

- ✅ Fixed Helm provider configuration error
- ✅ Added support for importing existing Azure resources
- ✅ Improved Azure DevOps pipeline with better error handling
- ✅ Added comprehensive documentation
- ✅ Created automated setup script

## 🆘 Troubleshooting

### Common Issues

**"Invalid provider configuration" error**
- ✅ **Fixed!** The providers.tf has been updated to connect to AKS dynamically.

**"Resource already exists" error**
- You need to import existing resources. See [terraform/IMPORT_GUIDE.md](terraform/IMPORT_GUIDE.md)

**Pipeline fails at Docker build**
- Verify ACR service connection is configured
- Ensure ACR admin is enabled

**Pipeline fails at Terraform**
- Ensure resources are imported first
- Check service connection permissions
- Review terraform.tfvars values

See the documentation for more troubleshooting tips.

## 📞 Support

- Review the comprehensive documentation in this repository
- Check Azure DevOps pipeline logs for specific errors
- Verify all prerequisites are met
- Ensure Azure CLI is authenticated

## 📄 License

[Add your license information here]

## 🤝 Contributing

[Add contributing guidelines here]

---

**Ready to get started?** → Open [QUICK_START.md](QUICK_START.md) and follow the 5-step process! 🚀
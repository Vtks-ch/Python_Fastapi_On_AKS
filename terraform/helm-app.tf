############################################
# Helm Release - FastAPI Application
# Deploys the FastAPI application to AKS
############################################
resource "helm_release" "fastapi" {
  name             = "fastapi"
  chart            = "${path.module}/../helm/fastapi"
  namespace        = "fastapi"
  create_namespace = true
  timeout          = 300  # 5 minutes

  # Wait for monitoring to be ready first
  depends_on = [
    helm_release.monitoring
  ]

  lifecycle {
    ignore_changes = [
      set,  # Ignore manual helm upgrades via pipeline
    ]
  }
}

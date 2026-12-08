############################################
# Helm Release - Monitoring Stack
# Deploys Prometheus and Grafana for monitoring
############################################
resource "helm_release" "monitoring" {
  name             = "monitoring"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  namespace        = "monitoring"
  create_namespace = true
  timeout          = 900    # 15 minutes for complete deployment
  wait             = true   # Wait for all resources to be ready
  wait_for_jobs    = true   # Wait for jobs to complete
  atomic           = true   # Rollback on failure
  cleanup_on_fail  = true   # Clean up resources on failure
  max_history      = 3      # Limit revision history

  values = [yamlencode({
    grafana = {
      service = {
        type = "LoadBalancer"
      }
      adminPassword = "admin"  # Change in production
    }
    prometheus = {
      prometheusSpec = {
        retention = "7d"  # Keep metrics for 7 days
        resources = {
          requests = {
            memory = "512Mi"
            cpu    = "250m"
          }
        }
      }
    }
  })]

  depends_on = [
    azurerm_kubernetes_cluster.aks
  ]
}

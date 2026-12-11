data "aws_eks_cluster_auth" "this" {
  name = module.eks.cluster_name
}

provider "helm" {
  kubernetes {
    host                   = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)
    token                  = data.aws_eks_cluster_auth.this.token
  }
}

# Prometheus, Alertmanager, Grafana, node-exporter and kube-state-metrics.
resource "helm_release" "kube_prometheus_stack" {
  name             = "kube-prometheus-stack"
  repository       = "https://prometheus-community.github.io/helm-charts"
  chart            = "kube-prometheus-stack"
  version          = "65.1.1"
  namespace        = "monitoring"
  create_namespace = true
  timeout          = 900

  values = [file("${path.module}/values/kube-prometheus-stack.yaml")]

  set_sensitive {
    name  = "grafana.adminPassword"
    value = var.grafana_admin_password
  }

  depends_on = [module.eks]
}

# OpenTelemetry Collector: receives OTLP traces, metrics and logs from apps and
# exports metrics to Prometheus. Add a traces backend (Tempo, Jaeger, X-Ray) in values.
resource "helm_release" "otel_collector" {
  name             = "otel-collector"
  repository       = "https://open-telemetry.github.io/opentelemetry-helm-charts"
  chart            = "opentelemetry-collector"
  version          = "0.108.0"
  namespace        = "observability"
  create_namespace = true

  values = [file("${path.module}/values/otel-collector.yaml")]

  depends_on = [helm_release.kube_prometheus_stack]
}

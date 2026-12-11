output "cluster_name" {
  description = "EKS cluster name."
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS API server endpoint."
  value       = module.eks.cluster_endpoint
}

output "kubeconfig_command" {
  description = "Run this to point kubectl at the cluster."
  value       = "aws eks update-kubeconfig --region ${var.region} --name ${module.eks.cluster_name}"
}

output "grafana_port_forward" {
  description = "Open Grafana locally at http://localhost:3000."
  value       = "kubectl -n monitoring port-forward svc/kube-prometheus-stack-grafana 3000:80"
}

output "otlp_endpoint" {
  description = "In-cluster OTLP endpoint for application instrumentation."
  value       = "http://otel-collector-opentelemetry-collector.observability.svc.cluster.local:4317"
}

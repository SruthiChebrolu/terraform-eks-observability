# Terraform EKS Observability Stack

![Terraform](https://github.com/SruthiChebrolu/terraform-eks-observability/actions/workflows/terraform.yml/badge.svg)
![Terraform](https://img.shields.io/badge/Terraform-1.6%2B-7B42BC)
![Kubernetes](https://img.shields.io/badge/EKS-1.31-326CE5)

Terraform that builds an Amazon EKS cluster with a full observability stack: Prometheus, Alertmanager and Grafana from `kube-prometheus-stack`, plus an OpenTelemetry Collector that receives traces, metrics and logs from applications over OTLP.

## Architecture

```
                        ┌────────────────────── VPC (3 AZs) ──────────────────────┐
                        │  public subnets: load balancers                          │
                        │  private subnets: EKS managed node group (1 to 4 nodes)  │
                        │                                                          │
  app pods ──OTLP──▶ OpenTelemetry Collector ──metrics──▶ Prometheus ──▶ Grafana   │
                        │        (observability ns)          (monitoring ns)       │
                        │                                        │                 │
                        │                                   Alertmanager ──▶ PagerDuty / Slack
                        └──────────────────────────────────────────────────────────┘
  EKS control plane logs (api, audit, authenticator) ──▶ CloudWatch Logs
```

## What it sets up

- **Network:** a VPC across 3 Availability Zones, with private subnets for nodes, public subnets for load balancers, and a single NAT gateway to keep dev costs down.
- **Cluster:** EKS 1.31 with a managed node group, the core add-ons, and control plane audit logs sent to CloudWatch.
- **Metrics and dashboards:** `kube-prometheus-stack` with 7-day retention, Grafana and default Kubernetes dashboards. It discovers ServiceMonitors in every namespace.
- **Alerting:** example rules for HTTP 5xx error rate above 5% and pods in a crash loop. Critical alerts go to their own Alertmanager receiver.
- **OpenTelemetry:** a two-replica Collector that receives OTLP over gRPC and HTTP, adds Kubernetes metadata to every signal, and exposes metrics to Prometheus.
- **FinOps:** `default_tags` puts `Owner`, `CostCenter` and `Environment` on every resource. Variable validation refuses to plan without them.
- **Secrets:** the Grafana admin password is a sensitive variable and is never stored in the code.

## Usage

```bash
export TF_VAR_grafana_admin_password='use-a-strong-password'

terraform init
terraform plan  -var-file=examples/dev.tfvars
terraform apply -var-file=examples/dev.tfvars

# Connect kubectl and open Grafana
$(terraform output -raw kubeconfig_command)
kubectl -n monitoring port-forward svc/kube-prometheus-stack-grafana 3000:80

# Send demo traces through the collector
kubectl apply -f examples/sample-app/deployment.yaml
```

Tear down with `terraform destroy -var-file=examples/dev.tfvars` to stop costs. EKS, the NAT gateway and the nodes are billed by the hour.

## CI

On every push and pull request, GitHub Actions runs:

- `terraform fmt -check`
- `terraform validate`
- TFLint
- a Checkov security scan

## Next steps

- Send traces to Grafana Tempo or AWS X-Ray
- Add OpenSearch for log search
- Use Karpenter for node autoscaling

## License

MIT

## Author

Venkata Sai Sruthi Chebrolu · [Portfolio](https://sruthichebrolu.github.io) · [LinkedIn](https://www.linkedin.com/in/venkata10)

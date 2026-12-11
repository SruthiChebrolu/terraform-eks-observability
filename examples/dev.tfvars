region              = "us-east-1"
cluster_name        = "obs-demo"
node_desired_size   = 2
node_instance_types = ["t3.large"]

tags = {
  Owner       = "your-name"
  CostCenter  = "learning"
  Environment = "dev"
  ManagedBy   = "terraform"
}

# grafana_admin_password: pass with TF_VAR_grafana_admin_password, never commit it

variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
  default     = "obs-demo"
}

variable "kubernetes_version" {
  description = "EKS control plane version."
  type        = string
  default     = "1.31"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.20.0.0/16"
}

variable "node_instance_types" {
  description = "Instance types for the managed node group."
  type        = list(string)
  default     = ["t3.large"]
}

variable "node_desired_size" {
  description = "Desired number of worker nodes."
  type        = number
  default     = 2

  validation {
    condition     = var.node_desired_size >= 1 && var.node_desired_size <= 10
    error_message = "node_desired_size must be between 1 and 10."
  }
}

variable "grafana_admin_password" {
  description = "Initial Grafana admin password. Pass it from a secret store, never commit it."
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "Tags applied to every resource (FinOps cost allocation)."
  type        = map(string)
  default = {
    Owner       = "platform-team"
    CostCenter  = "observability"
    Environment = "dev"
    ManagedBy   = "terraform"
  }

  validation {
    condition     = alltrue([for k in ["Owner", "CostCenter", "Environment"] : contains(keys(var.tags), k)])
    error_message = "tags must include Owner, CostCenter and Environment."
  }
}

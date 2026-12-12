terraform {
  required_version = ">= 1.6"
  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
  }
  # Local state, one Terraform workspace per cluster (dev, prod).
  # On EKS this becomes an S3 backend (M1).
}

provider "helm" {
  kubernetes = {
    config_path    = "~/.kube/config"
    config_context = local.kube_context
  }
}

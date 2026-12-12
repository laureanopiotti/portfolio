variable "repo_url" {
  type        = string
  description = "Public Git repo that Argo CD watches"
  default     = "https://github.com/laureanopiotti/portfolio.git"
}

variable "target_revision" {
  type        = string
  description = "Git branch Argo CD follows"
  default     = "main"
}

variable "argocd_chart_version" {
  type        = string
  description = "argo-cd Helm chart version; pinned so rebuilds are repeatable"
  default     = "10.20.9" # Argo CD v3.6.6
}

locals {
  # The Terraform workspace names the cluster: dev or prod.
  env          = terraform.workspace
  kube_context = "kind-${local.env}" # the EKS context later
}

check "workspace_is_a_cluster" {
  assert {
    condition     = contains(["dev", "prod"], terraform.workspace)
    error_message = "Select a cluster workspace first: terraform workspace select dev (or prod). Use make up ENV=..."
  }
}

# Layer 2: Terraform installs Argo CD and one "root" Application. Nothing else.
# The root app reads platform/clusters/<env>/ from git and creates whatever it finds there.
# The Terraform workspace (dev or prod) picks the cluster; `make up ENV=dev` selects it.

terraform {
  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
  }
}

provider "helm" {
  kubernetes = {
    config_path    = "~/.kube/config"
    config_context = "kind-${terraform.workspace}" # kind-dev or kind-prod
  }
}

# 1. Argo CD itself
resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = "10.20.9"
  namespace        = "argocd"
  create_namespace = true
}

# 2. The root Application ("app of apps")
resource "helm_release" "root" {
  name       = "root"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argocd-apps" # official chart that just creates Applications
  version    = "2.0.10"
  namespace  = "argocd"
  depends_on = [helm_release.argocd] # Argo CD must exist first

  values = [yamlencode({
    applications = {
      root = {
        namespace = "argocd"
        project   = "default"
        source = {
          repoURL        = "https://github.com/laureanopiotti/portfolio.git"
          targetRevision = "main"
          path           = "platform/clusters/${terraform.workspace}"
        }
        destination = {
          server    = "https://kubernetes.default.svc"
          namespace = "argocd"
        }
        syncPolicy = {
          automated = { prune = true, selfHeal = true }
        }
      }
    }
  })]
}

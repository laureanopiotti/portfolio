# Layer 2: Terraform installs only Argo CD and the root Application.
# Everything else in the cluster comes from git, through Argo CD.

resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = var.argocd_chart_version
  namespace        = "argocd"
  create_namespace = true # the only namespace not owned by Argo CD
  wait             = true
}

resource "helm_release" "root_app" {
  name       = "root-app"
  chart      = "${path.module}/root-app" # local chart holding the root Application
  namespace  = "argocd"
  depends_on = [helm_release.argocd] # the Application CRD must exist first

  set = [
    { name = "repoURL", value = var.repo_url },
    { name = "targetRevision", value = var.target_revision },
    { name = "env", value = local.env },
  ]
}

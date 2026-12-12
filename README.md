# DevOps / SRE Portfolio: Kubernetes with GitOps

A small orders app (frontend, API, background worker, Redis queue) running on Kubernetes, deployed by **Argo CD** from this repo. Built locally on **kind** first, then on **Amazon EKS** with **Terraform**.

Background: production experience running workloads on **ECS/Fargate** with **Terraform**. This repo shows the same habits on Kubernetes.

## How it fits together

Three layers, each created by the one before it:

1. **Cluster:** `infra/kind/` defines a `dev` and a `prod` cluster (`kind`).
2. **Bootstrap:** `infra/bootstrap/main.tf` (Terraform) installs Argo CD and one `root` Application.
3. **Everything else:** the `root` Application reads `platform/clusters/<env>/` and creates every Application listed there. Nothing is applied by hand: to change a cluster, change git.

```
localhost:8000 → Traefik → /      → web  (nginx page)
                         → /api/* → api  (FastAPI) → Redis queue → worker
```

## Repository layout

| Path | What it holds |
|------|---------------|
| `apps/api/` | Backend: `app/` (code, Dockerfile) and `chart/` (Helm chart, `values-<env>.yaml`) |
| `apps/web/` | Frontend: same `app/` + `chart/` layout |
| `infra/kind/` | Layer 1: kind cluster configs |
| `infra/bootstrap/` | Layer 2: Terraform for Argo CD + the root Application |
| `platform/clusters/<env>/` | Layer 3: the Argo CD Applications for each cluster |
| `platform/namespaces/` | Namespaces, the same in every cluster |
| `docs/adr/` | Decision records |

In production this would be three repos (app, infra, GitOps); why it is one here: [ADR 0001](docs/adr/0001-repo-layout.md).

## Run it locally

Needs Docker, kind, Terraform and kubectl.

```bash
make up ENV=dev              # cluster + app images + Argo CD
open http://localhost:8000   # the app (prod cluster: localhost:9000)
make argocd-ui ENV=dev       # Argo CD on https://localhost:8080
make down ENV=dev            # delete the cluster
```

## Roadmap

- [x] Bootstrap: kind clusters, Terraform installs Argo CD, app-of-apps
- [x] Backend and frontend as Helm charts, deployed by Argo CD
- [x] Traefik ingress with path routing
- [ ] Prod cluster with its own values
- [ ] Observability: Prometheus, Grafana, Loki, alerts
- [ ] Security: RBAC, NetworkPolicy, Pod Security
- [ ] CI: build, scan, push image, bump the tag in git
- [ ] EKS with Terraform: VPC, EKS, IAM, Karpenter

## License

MIT

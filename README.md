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

## How a change ships

1. Push app code to `main`. GitHub Actions (`build`) builds the image, pushes it to GHCR, and commits the new tag to `values-dev.yaml`.
2. Argo CD on the dev cluster sees that commit and deploys it.
3. Run the `promote` workflow. It opens a PR that copies dev's image tags to `values-prod.yaml`. Merging the PR deploys prod.

CI never touches a cluster: it only writes to git. Rolling back is `git revert`.

## Repository layout

| Path | What it holds |
|------|---------------|
| `apps/api/` | Backend: `app/` (code, Dockerfile) and `chart/` (Helm chart, `values-<env>.yaml`) |
| `apps/web/` | Frontend: same `app/` + `chart/` layout |
| `infra/kind/` | Layer 1: kind cluster configs |
| `infra/bootstrap/` | Layer 2: Terraform for Argo CD + the root Application |
| `platform/clusters/<env>/` | Layer 3: the Argo CD Applications for each cluster |
| `platform/namespaces/` | Namespaces, the same in every cluster |
| `.github/workflows/` | CI: `build` (image + dev tag), `promote` (PR to prod) |
| `docs/adr/` | Decision records |

In production this would be three repos (app, infra, GitOps); why it is one here: [ADR 0001](docs/adr/0001-repo-layout.md).

## Run it locally

Needs Docker, kind, Terraform and kubectl.

```bash
make up ENV=dev              # cluster + Argo CD (images come from GHCR)
open http://localhost:8000   # the app (prod cluster: localhost:9000)
make argocd-ui ENV=dev       # Argo CD on https://localhost:8080
make down ENV=dev            # delete the cluster
```

## Roadmap

- [x] Bootstrap: kind clusters, Terraform installs Argo CD, app-of-apps
- [x] Backend and frontend as Helm charts, deployed by Argo CD
- [x] Traefik ingress with path routing
- [x] Prod cluster with its own values
- [x] Observability: Prometheus, Grafana, Loki, alerts
- [x] Security: RBAC, NetworkPolicy, Pod Security
- [x] CI: build and push images, bump the tag in git, promote to prod by PR
- [ ] EKS with Terraform: VPC, EKS, IAM, Karpenter

## License

MIT

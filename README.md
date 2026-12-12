# DevOps / SRE Portfolio — Kubernetes on AWS EKS

End-to-end platform project: a small service deployed to **Amazon EKS**, provisioned with **Terraform**, packaged with **Helm**, and shipped through **CI/CD** with observability and reliability practices baked in.

## Background

- Production experience running workloads on **ECS/Fargate** with **Terraform**.
- Kubernetes fundamentals practiced locally on **kind**: Deployments, Services, liveness/readiness probes, HPA, PodDisruptionBudgets, Ingress (Traefik), Helm.

This repo takes those skills to a production-style EKS setup.

## Repository layout

| Path | Purpose |
|------|---------|
| `app/` | Sample service (containerized); moves to `apps/api/` in Step 2 |
| `infra/kind/` | Layer 1: local `dev` and `prod` kind clusters |
| `infra/bootstrap/` | Layer 2: Terraform installs Argo CD + the root Application (one workspace per cluster) |
| `platform/clusters/<env>/` | Layer 3: Argo CD Applications per cluster (app-of-apps) |
| `platform/namespaces/` | Namespaces, same in every cluster |
| `infra/terraform/` | AWS infrastructure for EKS (later) |
| `.github/workflows/` | CI/CD pipelines |
| `docs/` | Plan, architecture notes, runbooks, screenshots |

## Run it locally

```bash
make up ENV=dev          # kind cluster + Argo CD + root app (prod: ENV=prod)
make argocd-ui ENV=dev   # https://localhost:8080 (prod: 9080)
make down-all            # delete both clusters
```

## Roadmap

- [ ] Sample app with health endpoints and Dockerfile
- [ ] Local stack on kind (Helm chart, probes, HPA, PDB, Ingress)
- [ ] Terraform: VPC + EKS + managed node groups + ECR (remote state in S3)
- [ ] IRSA / Pod Identity, AWS Load Balancer Controller, ExternalDNS
- [ ] CI: lint, test, build, scan, push image
- [ ] CD: GitOps with Argo CD
- [ ] Observability: Prometheus, Grafana, alerting, SLOs
- [ ] Autoscaling: HPA + Karpenter
- [ ] Runbooks and incident-response docs

## License

MIT

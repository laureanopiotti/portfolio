# DevOps / SRE Portfolio — Kubernetes on AWS EKS

End-to-end platform project: a small service deployed to **Amazon EKS**, provisioned with **Terraform**, packaged with **Helm**, and shipped through **CI/CD** with observability and reliability practices baked in.

## Background

- Production experience running workloads on **ECS/Fargate** with **Terraform**.
- Kubernetes fundamentals practiced locally on **kind**: Deployments, Services, liveness/readiness probes, HPA, PodDisruptionBudgets, Ingress (Traefik), Helm.

This repo takes those skills to a production-style EKS setup.

## Repository layout

| Path | Purpose |
|------|---------|
| `app/` | Sample service (containerized) |
| `infra/terraform/` | AWS infrastructure: VPC, EKS, IAM, ECR |
| `k8s/helm/` | Helm chart(s) for the service |
| `k8s/manifests/` | Raw manifests / kind experiments |
| `.github/workflows/` | CI/CD pipelines |
| `docs/` | Architecture notes, runbooks, ADRs |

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

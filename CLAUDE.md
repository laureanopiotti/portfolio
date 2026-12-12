# Portfolio repo: working notes for Claude Code

This repo is an EKS / GitOps portfolio project. The full plan lives in `docs/PLAN.md`
(exported from the "EKS Portfolio Project" Claude Doc on 2026-12-12).

- Follow `docs/PLAN.md`, one step at a time, in its build order: local kind clusters first, EKS last.
- Nothing in the cluster is created by hand: kind config -> Terraform bootstrap (Argo CD + root app) -> everything else via Argo CD from git.
- Two clusters, `dev` and `prod`, each with its own Argo CD watching `platform/clusters/<env>/`.
- Explain new Kubernetes concepts briefly as they come up (the owner knows ECS well, Kubernetes less).
- End each step with a commit and the "Prove it" check from the plan.
- The repo already has `app/`, `k8s/` and `infra/`; reconcile them with the plan's layout rather than duplicating.

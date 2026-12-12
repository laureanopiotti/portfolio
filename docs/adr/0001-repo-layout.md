# ADR 0001: One repo, laid out like three

- **Status:** Accepted
- **Date:** 2026-12-12

## Context

With ECS I ran one repo per app (backend, frontend) plus one infrastructure repo holding Terraform for both the AWS resources and the ECS services. Each app repo's GitHub Actions workflow had AWS credentials and deployed by pushing: it ran Terraform or `ecs update-service` against the infrastructure repo.

With Kubernetes and Argo CD the deploy is **pulled**. Argo CD runs inside each cluster, watches git and makes the cluster match it. That changes where "what runs in the cluster" is declared: it leaves Terraform and gets a home of its own.

## How production teams usually split it

| Repo | Holds | Changed by |
| --- | --- | --- |
| App repos (`api`, `web`, ...) | Code, Dockerfile, tests, CI that builds and pushes the image | Developers |
| Infra repo | Terraform for AWS: VPC, EKS, IAM, ECR, and the Argo CD bootstrap | Platform team |
| GitOps (config) repo | Argo CD Applications, Helm values per environment, image tags | CI bot (dev), approved PRs (prod) |

Deploy flow:

```
app repo CI ──► build, scan, push image to ECR (tag = git SHA)
            └─► commit the new tag to the GitOps repo (values-dev.yaml)
Argo CD (in each cluster) ──watches──► GitOps repo ──► syncs
promotion to prod = a PR copying the tag into values-prod.yaml
```

Why the config repo is separate from the app repos:

- **CI never holds cluster credentials.** It can only write to git; Argo CD, inside the cluster, applies changes.
- **Deploy history is its own git log.** Rollback is `git revert`; drift is corrected automatically.
- **No CI loops.** A bot commit of an image tag into the app repo would trigger another build.
- **Approvals per environment.** CODEOWNERS on `prod` values, while developers merge code freely.
- **One place to read an environment.** With many services, "what runs in prod" is one folder, not N repos.

The Helm chart either lives in the app repo and is published to an OCI registry (ECR stores charts), or is one shared chart owned by the platform team that every service feeds values into.

## Decision

Keep **one public repo** for this portfolio, so a reviewer opens one link, but lay its folders out so each maps to one of the production repos:

| Folder | Would be, in production |
| --- | --- |
| `apps/<name>/app/`, `apps/<name>/chart/` | The app repo (code, Dockerfile, chart) |
| `platform/` | The GitOps repo (Applications per cluster, shared namespaces) |
| `apps/<name>/chart/values-<env>.yaml` | GitOps repo values; kept beside the chart here for readability |
| `infra/` | The infra repo (kind now, Terraform VPC/EKS later, Argo CD bootstrap) |
| `.github/workflows/` | CI, scoped by path: `apps/**` builds images, `infra/**` runs `terraform plan` |

## Consequences

- CI (M3) commits image tags into this same repo, so the build workflow needs a path filter (or `[skip ci]`) to ignore its own commits. A real split would not need this.
- Everyone with write access to the repo can change every layer. In production, separate repos (or CODEOWNERS per folder) would separate those permissions.
- Splitting later is mechanical: each top-level folder moves to its own repo, and the Argo CD `repoURL`s change.

## Alternatives considered

- **Three repos now:** realistic, but three links to follow for a reviewer and more setup for no learning gain.
- **Argo CD Image Updater or Kargo** instead of CI committing tags: fewer moving parts in CI, but less visible in git history. Worth mentioning, not needed here.

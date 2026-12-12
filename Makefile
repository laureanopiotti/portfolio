# Usage: make up ENV=dev | make up ENV=prod | make down ENV=dev | make down-all | make argocd-ui ENV=dev
ENV  ?= dev
ENVS := dev prod
TF   := terraform -chdir=infra/bootstrap
KCTX := kind-$(ENV)

# Argo CD UI port per cluster (apps: dev on :8000, prod on :9000)
UI_PORT_dev  := 8080
UI_PORT_prod := 9080

.PHONY: up down up-all down-all argocd-ui check-env

check-env:
	@case "$(ENV)" in dev|prod) ;; *) echo "ENV must be dev or prod (got: $(ENV))"; exit 1 ;; esac

up: check-env    ## layer 1 (kind cluster) + layer 2 (Argo CD + root app)
	kind get clusters | grep -qx $(ENV) || kind create cluster --config infra/kind/kind-config-$(ENV).yaml
	$(TF) init -input=false
	$(TF) workspace select -or-create $(ENV)
	$(TF) apply -auto-approve -input=false

down: check-env  ## delete the cluster and its Terraform state
	kind delete cluster --name $(ENV)
	rm -rf infra/bootstrap/terraform.tfstate.d/$(ENV)

up-all:
	@for e in $(ENVS); do $(MAKE) up ENV=$$e || exit 1; done

down-all:
	@for e in $(ENVS); do $(MAKE) down ENV=$$e; done

argocd-ui: check-env  ## prints the admin password, then serves https://localhost:8080 (dev) or :9080 (prod)
	@printf "user admin, password: "; kubectl --context $(KCTX) -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d; echo
	@echo "open https://localhost:$(UI_PORT_$(ENV))"
	kubectl --context $(KCTX) -n argocd port-forward svc/argocd-server $(UI_PORT_$(ENV)):443

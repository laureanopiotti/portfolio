# make up ENV=dev       create the dev cluster, load the app images, install Argo CD
# make down ENV=dev     delete the dev cluster
# make argocd-ui ENV=dev  open the Argo CD UI on https://localhost:8080
# make grafana-ui ENV=dev open Grafana on http://localhost:3000
# Use ENV=prod for the prod cluster.

ENV ?= dev
# App image tag; must match image: in apps/*/chart/values.yaml
TAG := 0.1.2

up:
	kind create cluster --config infra/kind/kind-config-$(ENV).yaml
	$(MAKE) images
	cd infra/bootstrap && terraform init && terraform workspace select -or-create $(ENV) && terraform apply -auto-approve

# kind has no image registry, so we build the images here and copy them into the cluster
images:
	docker build -t portfolio/api:$(TAG) apps/api/app
	docker build -t portfolio/web:$(TAG) apps/web/app
	kind load docker-image portfolio/api:$(TAG) portfolio/web:$(TAG) --name $(ENV)

down:
	kind delete cluster --name $(ENV)
	rm -rf infra/bootstrap/terraform.tfstate.d/$(ENV)

argocd-ui:
	@echo "user: admin  password: $$(kubectl --context kind-$(ENV) -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d)"
	kubectl --context kind-$(ENV) -n argocd port-forward svc/argocd-server 8080:443

grafana-ui:
	@echo "user: admin  password: $$(kubectl --context kind-$(ENV) -n monitoring get secret monitoring-grafana -o jsonpath='{.data.admin-password}' | base64 -d)"
	kubectl --context kind-$(ENV) -n monitoring port-forward svc/monitoring-grafana 3000:80

# make up ENV=dev       create the dev cluster and install Argo CD
# make down ENV=dev     delete the dev cluster
# make argocd-ui ENV=dev  open the Argo CD UI on https://localhost:8080
# make grafana-ui ENV=dev open Grafana on http://localhost:3000
# make break ENV=dev     send failing requests for 7 minutes, to fire the ApiHighErrorRate alert
# Use ENV=prod for the prod cluster.

ENV ?= dev
# Where each cluster's app answers (see infra/kind/)
PORT := $(if $(filter prod,$(ENV)),9000,8000)

up:
	kind create cluster --config infra/kind/kind-config-$(ENV).yaml
	cd infra/bootstrap && terraform init && terraform workspace select -or-create $(ENV) && terraform apply -auto-approve

down:
	kind delete cluster --name $(ENV)
	rm -rf infra/bootstrap/terraform.tfstate.d/$(ENV)

argocd-ui:
	@echo "user: admin  password: $$(kubectl --context kind-$(ENV) -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d)"
	kubectl --context kind-$(ENV) -n argocd port-forward svc/argocd-server 8080:443

grafana-ui:
	@echo "user: admin  password: $$(kubectl --context kind-$(ENV) -n monitoring get secret monitoring-grafana -o jsonpath='{.data.admin-password}' | base64 -d)"
	kubectl --context kind-$(ENV) -n monitoring port-forward svc/monitoring-grafana 3000:80

break:
	@echo "Sending errors to http://localhost:$(PORT)/api/fail for 7 minutes (Ctrl+C to stop)..."
	@end=$$(( $$(date +%s) + 420 )); while [ $$(date +%s) -lt $$end ]; do curl -s -o /dev/null localhost:$(PORT)/api/fail; sleep 0.2; done


.PHONY: all up apply test clean status

PROFILE ?= task5
DRIVER ?= docker
CNI ?= calico
NAMESPACE ?= propdevelopment
KUBECTL ?= kubectl
MINIKUBE ?= minikube

all: clean test

up:
	chmod +x ./minikube-up.sh
	PROFILE=$(PROFILE) DRIVER=$(DRIVER) CNI=$(CNI) ./minikube-up.sh
	$(KUBECTL) create namespace $(NAMESPACE) --dry-run=client -o yaml | $(KUBECTL) apply -f -
	$(MAKE) apply

apply:
	$(KUBECTL) apply -f workloads.yaml
	$(KUBECTL) apply -f non-admin-api-allow.yaml
	$(KUBECTL) -n $(NAMESPACE) rollout status deployment/front-end-app --timeout=120s
	$(KUBECTL) -n $(NAMESPACE) rollout status deployment/back-end-api-app --timeout=120s
	$(KUBECTL) -n $(NAMESPACE) rollout status deployment/admin-front-end-app --timeout=120s
	$(KUBECTL) -n $(NAMESPACE) rollout status deployment/admin-back-end-api-app --timeout=120s
	$(KUBECTL) -n $(NAMESPACE) rollout status deployment/isolated-app --timeout=120s

test: up
	chmod +x tests.sh
	./tests.sh

status:
	$(KUBECTL) -n $(NAMESPACE) get pods,svc,networkpolicy

clean:
	-$(MINIKUBE) delete -p $(PROFILE)

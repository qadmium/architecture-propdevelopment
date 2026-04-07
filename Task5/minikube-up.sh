#!/usr/bin/env bash
set -euo pipefail

profile="${PROFILE:-task5}"
driver="${DRIVER:-docker}"
cni="${CNI:-calico}"
memory="${MEMORY:-1900}"

if ! command -v minikube >/dev/null 2>&1; then
  echo "minikube not found" >&2
  exit 1
fi

if ! command -v kubectl >/dev/null 2>&1; then
  echo "kubectl not found" >&2
  exit 1
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "docker not found" >&2
  exit 1
fi

if [[ "$driver" != "docker" ]]; then
  echo "Only docker driver is supported for Task5" >&2
  exit 1
fi

docker info >/dev/null

echo "profile=${profile} driver=${driver} cni=${cni} memory=${memory}MiB"

minikube start -p "$profile" --driver="$driver" --cni="$cni" --memory="$memory" --wait=all

kubectl config use-context "$profile" >/dev/null
kubectl wait --for=condition=Ready node/"$(kubectl get nodes -o name | head -n 1 | cut -d/ -f2)" --timeout=180s >/dev/null

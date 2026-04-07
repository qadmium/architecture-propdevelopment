#!/usr/bin/env bash
set -euo pipefail

command -v kubectl >/dev/null 2>&1 || { echo "kubectl not found" >&2; exit 1; }

current_context="$(kubectl config current-context)"
[[ "$current_context" == "minikube" ]] || { echo "need minikube context (got: $current_context)" >&2; exit 1; }

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

kubectl apply -f "$script_dir/roles.yaml"

echo "ok: roles + namespace applied"

#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_DIR="${ROOT_DIR}/.generated-users"

CA_CERT="${HOME}/.minikube/ca.crt"
CA_KEY="${HOME}/.minikube/ca.key"

command -v kubectl >/dev/null 2>&1 || { echo "kubectl not found" >&2; exit 1; }
command -v openssl >/dev/null 2>&1 || { echo "openssl not found" >&2; exit 1; }

current_context="$(kubectl config current-context)"
[[ "$current_context" == "minikube" ]] || { echo "need minikube context (got: $current_context)" >&2; exit 1; }
[[ -r "$CA_CERT" && -r "$CA_KEY" ]] || { echo "can't read minikube CA: $CA_CERT / $CA_KEY" >&2; exit 1; }

mkdir -p "$OUT_DIR"

mkuser(){
  user="$1"
  group="$2"

  user_dir="$OUT_DIR/$user"
  mkdir -p "$user_dir"

  user_key="$user_dir/$user.key"
  user_csr="$user_dir/$user.csr"
  user_crt="$user_dir/$user.crt"
  subject="/CN=$user/O=$group"

  [[ -f "$user_key" ]] || openssl genrsa -out "$user_key" 2048 >/dev/null 2>&1
  openssl req -new -key "$user_key" -out "$user_csr" -subj "$subject" >/dev/null 2>&1
  openssl x509 -req -in "$user_csr" -CA "$CA_CERT" -CAkey "$CA_KEY" -CAcreateserial -out "$user_crt" -days 365 >/dev/null 2>&1

  kubectl config set-credentials "$user" --client-certificate="$user_crt" --client-key="$user_key" >/dev/null
  kubectl config set-context "minikube-$user" --cluster=minikube --user="$user" >/dev/null
}

mkuser manager propdev-managers
mkuser developer propdev-developers
mkuser infosec propdev-infosec

echo "ok: contexts -> minikube-manager, minikube-developer, minikube-infosec"

#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="propdevelopment"

ok() {
  local from_role="$1"
  local to_service="$2"
  echo "[OK ] ${from_role} -> ${to_service}"
}

fail() {
  local msg="$1"
  echo "[FAIL] ${msg}" >&2
  exit 1
}

run_wget() {
  local from_role="$1"
  local to_service="$2"

  kubectl -n "$NAMESPACE" run "test-$RANDOM" \
    --rm -i --restart=Never \
    --image=busybox:1.36 \
    --labels "role=${from_role}" \
    --command -- sh -c "wget -qO- --timeout=2 http://${to_service} >/dev/null"
}

expect_allow() {
  local from_role="$1"
  local to_service="$2"

  if run_wget "$from_role" "$to_service"; then
    ok "$from_role" "$to_service"
  else
    fail "expected ALLOW but got DENY: ${from_role} -> ${to_service}"
  fi
}

expect_deny() {
  local from_role="$1"
  local to_service="$2"

  if run_wget "$from_role" "$to_service"; then
    fail "expected DENY but got ALLOW: ${from_role} -> ${to_service}"
  else
    echo "[OK ] DENY as expected: ${from_role} -> ${to_service}"
  fi
}

kubectl get ns "$NAMESPACE" >/dev/null

expect_allow front-end back-end-api-app
expect_allow back-end-api front-end-app
expect_allow admin-front-end admin-back-end-api-app
expect_allow admin-back-end-api admin-front-end-app

expect_deny front-end admin-back-end-api-app
expect_deny admin-front-end back-end-api-app

expect_deny front-end isolated-app
expect_deny back-end-api isolated-app
expect_deny admin-front-end isolated-app

echo "ALL TESTS PASSED"

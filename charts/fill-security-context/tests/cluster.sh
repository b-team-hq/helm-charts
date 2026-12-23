#!/bin/sh
# Installs the chart on the cluster kubectl points at and checks which pods get in.
# The pods are never created: --dry-run=server stops after the API server's checks.
set -eu
cd "$(dirname "$0")/.."

# expect <allowed|refused> <namespace> <pod spec>
# Tries for 30 seconds, because a new policy takes a moment to become active.
expect() {
  for _ in $(seq 30); do
    if out=$(kubectl run test --image=nginx --dry-run=server -n "$2" --overrides="{\"spec\": $3}" 2>&1); then
      result=allowed
    elif echo "$out" | grep -q "violates PodSecurity"; then
      result=refused
    else
      result=error
    fi
    if [ "$result" = "$1" ]; then
      echo "ok: $1 in $2: $3"
      return
    fi
    sleep 1
  done
  echo "FAILED: should be $1 in $2: $3"
  echo "$out"
  exit 1
}

plain='{}'
root='{"securityContext": {"runAsUser": 0}}'
host='{"hostNetwork": true}'

for namespace in one two; do
  kubectl create namespace $namespace
  kubectl label namespace $namespace pod-security.kubernetes.io/enforce=restricted
done

echo "Without the policy"
expect refused one "$plain"

echo "All namespaces"
helm install fill-security-context . --namespace one
expect allowed one "$plain"
expect allowed two "$plain"
expect refused one "$root"
expect refused one "$host"
helm uninstall fill-security-context --namespace one
expect refused one "$plain"

echo "Single namespace"
helm install fill-security-context . --namespace one --set installMode=SingleNamespace
expect allowed one "$plain"
expect refused two "$plain"
expect refused one "$root"
helm uninstall fill-security-context --namespace one
expect refused one "$plain"

echo "Own namespace list, without a user or group"
helm install fill-security-context . --namespace one --set "excludedNamespaces={two}" --set runAsUser=null --set fsGroup=null
expect allowed one "$plain"
expect refused two "$plain"
expect refused one "$root"
helm uninstall fill-security-context --namespace one

kubectl delete namespace one two --wait=false

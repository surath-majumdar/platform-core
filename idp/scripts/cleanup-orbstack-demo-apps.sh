#!/usr/bin/env bash
set -euo pipefail

DRY_RUN="${1:-}"

# Protected infrastructure & database namespaces (never deleted)
PROTECTED_NS_REGEX='^(default|kube-system|kube-public|kube-node-lease|vault|argocd|arc-systems|arc-runners|external-secrets|monitoring|prometheus|grafana|postgres|postgresql|database|backstage|idp|devhub|devcenter|ingress-nginx|cert-manager|local-path-storage)$'

# Protected workload names (extra safeguard)
PROTECTED_APP_REGEX='(postgres|pgadmin|redis|kafka|zookeeper|vault|argocd|backstage|prometheus|grafana|loki|alertmanager|external-secrets|arc-|ghalistener|coredns|metrics-server)'

echo "=== 1. Full Inventory of Running Applications in OrbStack ==="
kubectl get deploy,sts -A -o custom-columns=\
"NAMESPACE:.metadata.namespace,KIND:.kind,NAME:.metadata.name,READY:.status.readyReplicas,IMAGE:.spec.template.spec.containers[*].image"
echo ""

# 2. Identify Deployments belonging to DemoApplication.java (ghcr.io/smtech-io/* or /app/app.jar)
TARGET_DEPLOYMENTS=()
TARGET_NAMESPACES=()

while IFS=$'\t' read -r ns name image; do
  [ -z "$ns" ] && continue

  # Skip protected infrastructure namespaces and protected app names
  if [[ "$ns" =~ $PROTECTED_NS_REGEX ]] || [[ "$name" =~ $PROTECTED_APP_REGEX ]] || [[ "$image" =~ $PROTECTED_APP_REGEX ]]; then
    continue
  fi

  IS_DEMO_APP="false"

  # Match 1: Image pushed from smtech-io Golden Path CI
  if [[ "$image" == ghcr.io/smtech-io/* ]]; then
    IS_DEMO_APP="true"
  fi

  # Match 2: Pod running /app/app.jar (Spring Boot DemoApplication container)
  if [ "$IS_DEMO_APP" = "false" ]; then
    POD_CMD=$(kubectl get pods -n "$ns" -l "app=${name}" -o jsonpath='{.items[0].spec.containers[0].command[*]} {.items[0].spec.containers[0].args[*]}' 2>/dev/null || true)
    if [[ "$POD_CMD" == *"/app/app.jar"* ]]; then
      IS_DEMO_APP="true"
    fi
  fi

  if [ "$IS_DEMO_APP" = "true" ]; then
    TARGET_DEPLOYMENTS+=("${ns}/${name} (${image})")
    if [[ ! " ${TARGET_NAMESPACES[*]:-} " =~ " ${ns} " ]]; then
      TARGET_NAMESPACES+=("$ns")
    fi
  fi
done < <(kubectl get deploy -A -o jsonpath='{range .items[*]}{.metadata.namespace}{"\t"}{.metadata.name}{"\t"}{.spec.template.spec.containers[0].image}{"\n"}{end}')

if [ ${#TARGET_DEPLOYMENTS[@]} -eq 0 ]; then
  echo "No DemoApplication.java workloads found in OrbStack."
  exit 0
fi

echo "=== 2. DemoApplication.java Workloads Identified for Deletion ==="
for item in "${TARGET_DEPLOYMENTS[@]}"; do
  echo "  - Deployment: ${item}"
done
echo ""
echo "Namespaces to delete (dedicated app namespaces only):"
for ns in "${TARGET_NAMESPACES[@]}"; do
  echo "  - Namespace:  ${ns}"
done
echo ""

if [ "$DRY_RUN" = "--dry-run" ]; then
  echo "[DRY RUN] Nothing was deleted."
  exit 0
fi

read -r -p "Type 'DELETE APPS' to remove these DemoApplication workloads (Postgres & core infra will be kept): " CONFIRM
if [ "$CONFIRM" != "DELETE APPS" ]; then
  echo "Aborted."
  exit 1
fi

# 3. Delete matching ArgoCD Applications first (if ArgoCD CRD exists) so ArgoCD does not recreate them
if kubectl get crd applications.argoproj.io >/dev/null 2>&1; then
  for ns in "${TARGET_NAMESPACES[@]}"; do
    APP_BASE="${ns%-dev}"
    APP_BASE="${APP_BASE%-prod}"
    for argo_app in $(kubectl get applications.argoproj.io -n argocd -o jsonpath='{.items[*].metadata.name}' 2>/dev/null); do
      if [[ "$argo_app" == "$APP_BASE"* ]] || [[ "$argo_app" == "$ns"* ]]; then
        echo "Deleting ArgoCD Application: argocd/${argo_app}..."
        kubectl delete application.argoproj.io "$argo_app" -n argocd --ignore-not-found
      fi
    done
  done
fi

# 4. Delete dedicated app namespaces (cascades Deployments, Pods, Services, ExternalSecrets, ServiceMonitors)
for ns in "${TARGET_NAMESPACES[@]}"; do
  echo "Deleting namespace ${ns}..."
  kubectl delete namespace "$ns" --wait=false
done

echo ""
echo "=== 3. Remaining Workloads (Postgres & Core Platform Preserved) ==="
kubectl get deploy,sts -A
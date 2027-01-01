#!/usr/bin/env bash
# Creates (or reuses) a local kind cluster with Prometheus and KEDA.
# Uses rootful Podman, so it asks for sudo.
set -euo pipefail

CLUSTER_NAME="predictive"
NODE_IMAGE="kindest/node:v1.36.4@sha256:099e049362a1526b2db71494e1947aae99bd16290d7c895f2b7ea312e3cbfaed"
KEDA_CHART_VERSION="2.21.2"
PROM_CHART_VERSION="97.3.1"
HELM_TIMEOUT="${HELM_TIMEOUT:-30m}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONTEXT="kind-${CLUSTER_NAME}"
export KUBECONFIG="$HOME/.kube/predictive-scaler.config"

log() { echo "==> $*"; }
die() { echo "ERROR: $*" >&2; exit 1; }

for cmd in kind kubectl helm podman sudo grep; do
  command -v "$cmd" >/dev/null || die "missing required command: $cmd"
done
[[ $EUID -ne 0 ]] || die "run as a normal user; the script calls sudo itself"

# sudo may not search /usr/local/bin, so pass the full path
KIND_BIN="$(command -v kind)"
run_kind() { sudo env KIND_EXPERIMENTAL_PROVIDER=podman "$KIND_BIN" "$@"; }

clusters="$(run_kind get clusters)"
if grep -qx "$CLUSTER_NAME" <<< "$clusters"; then
  log "Reusing cluster $CLUSTER_NAME"
else
  log "Creating cluster $CLUSTER_NAME"
  run_kind create cluster --name "$CLUSTER_NAME" --image "$NODE_IMAGE" --wait 5m
fi

log "Writing kubeconfig to $KUBECONFIG"
mkdir -p "$(dirname "$KUBECONFIG")"
(umask 077; run_kind get kubeconfig --name "$CLUSTER_NAME" > "$KUBECONFIG")
chmod 600 "$KUBECONFIG"
kubectl --context "$CONTEXT" wait --for=condition=Ready node --all --timeout=2m

log "Adding Helm repositories"
helm repo add kedacore https://kedacore.github.io/charts --force-update
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts --force-update
helm repo update kedacore prometheus-community

log "Installing kube-prometheus-stack $PROM_CHART_VERSION"
helm upgrade --install monitoring prometheus-community/kube-prometheus-stack \
  --kube-context "$CONTEXT" --namespace monitoring --create-namespace \
  --version "$PROM_CHART_VERSION" \
  --values "$SCRIPT_DIR/values-monitoring.yaml" \
  --wait --timeout "$HELM_TIMEOUT"

log "Installing KEDA $KEDA_CHART_VERSION"
helm upgrade --install keda kedacore/keda \
  --kube-context "$CONTEXT" --namespace keda --create-namespace \
  --version "$KEDA_CHART_VERSION" \
  --wait --timeout "$HELM_TIMEOUT"

log "Waiting for the external metrics API"
kubectl --context "$CONTEXT" wait --for=condition=Available \
  apiservice/v1beta1.external.metrics.k8s.io --timeout=5m

log "Done. Use: export KUBECONFIG=$KUBECONFIG"

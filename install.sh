#!/bin/bash
set -euo pipefail

NAMESPACE="monitoring"
RELEASE="kube-prometheus-stack"

echo "==> Ensuring local-path provisioner is installed..."
kubectl get storageclass local-path &>/dev/null || \
  kubectl apply -f https://raw.githubusercontent.com/rancher/local-path-provisioner/master/deploy/local-path-storage.yaml

echo "==> Adding Helm repo..."
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

echo "==> Installing kube-prometheus-stack..."
helm upgrade --install "$RELEASE" prometheus-community/kube-prometheus-stack \
  --namespace "$NAMESPACE" --create-namespace \
  -f helm/values.yaml

echo "==> Applying ServiceMonitors for gcast-proxy..."
kubectl apply -f k8s/servicemonitor.yaml
kubectl apply -f k8s/servicemonitor-staging.yaml

echo "==> Applying dashboard ConfigMap..."
kubectl apply -f k8s/dashboard-configmap.yaml

echo ""
echo "Done! Grafana is available at:"
echo "  https://grafana.api.gcast.app"
echo ""
echo "Credentials are stored in the grafana-credentials secret (monitoring namespace)."
echo "To check locally via port-forward:"
echo "  kubectl port-forward svc/${RELEASE}-grafana 3001:80 -n ${NAMESPACE}"

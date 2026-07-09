#!/bin/bash
set -euo pipefail

NAMESPACE="monitoring"
SECRET="grafana-credentials"

echo "Grafana credentials (from secret '$SECRET' in namespace '$NAMESPACE'):"
echo "  Username: $(kubectl get secret -n "$NAMESPACE" "$SECRET" -o jsonpath='{.data.admin-user}' | base64 -d)"
echo "  Password: $(kubectl get secret -n "$NAMESPACE" "$SECRET" -o jsonpath='{.data.admin-password}' | base64 -d)"

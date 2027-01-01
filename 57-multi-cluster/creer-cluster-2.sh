#!/usr/bin/env bash
# Activité 10, partie 55 (étape 274) : deuxième cluster K3s (k3d) joignable par Argo CD du K3s principal.
# - API exposée sur l'IP de la VM (10.0.2.15:6550) avec ce nom dans le certificat (tls-san)
# - kubeconfig SÉPARÉ : ~/.kube/cluster-2.yaml (jamais commité : il contient des clés)
set -euo pipefail

VM_IP="${VM_IP:-10.0.2.15}"
KCFG="$HOME/.kube/cluster-2.yaml"

# 1. La partie 54 est documentée : on libère la RAM du cluster Flux
if k3d cluster get flux-test >/dev/null 2>&1; then
  k3d cluster delete flux-test
  rm -f "$HOME/.kube/flux-test.yaml"
fi

# 2. Le second cluster
k3d cluster create cluster-2 \
  --servers 1 --agents 0 \
  --api-port "0.0.0.0:6550" \
  -p "30081:30080@server:0" \
  --k3s-arg "--tls-san=${VM_IP}@server:0" \
  --k3s-arg "--disable=traefik@server:0" \
  --k3s-arg "--disable=metrics-server@server:0" \
  --kubeconfig-update-default=false --kubeconfig-switch-context=false \
  --wait --timeout 5m

# 3. kubeconfig à part, pointant sur l'IP de la VM (joignable depuis les pods du K3s principal)
k3d kubeconfig get cluster-2 > "$KCFG"
sed -i -E "s#server: https://[^:]+:6550#server: https://${VM_IP}:6550#" "$KCFG"
chmod 600 "$KCFG"

echo "--- vérification"
grep 'server:' "$KCFG"
kubectl --kubeconfig "$KCFG" get nodes -o wide
k3d cluster list
free -h

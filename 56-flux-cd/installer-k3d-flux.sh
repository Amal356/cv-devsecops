#!/usr/bin/env bash
# Activité 10, partie 54 (étape 271) : cluster de TEST séparé (k3d = K3s dans Docker) + Flux CD.
# Le cluster principal (K3s de la VM) n'est pas touché : le kubeconfig du cluster de test est à part.
set -euo pipefail
export KUBECONFIG="$HOME/.kube/flux-test.yaml"
command -v k3d  >/dev/null || curl -fsSL https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash
command -v flux >/dev/null || curl -fsSL https://fluxcd.io/install.sh | sudo bash
k3d version | head -1; flux version --client
if ! k3d cluster list flux-test >/dev/null 2>&1; then
  # 1 seul nœud, sans Traefik ni metrics-server (économie de RAM) ; NodePort 30080 publié sur la VM
  k3d cluster create flux-test --servers 1 --agents 0 \
    --kubeconfig-update-default=false --kubeconfig-switch-context=false \
    -p "30080:30080@server:0" \
    --k3s-arg "--disable=traefik@server:0" --k3s-arg "--disable=metrics-server@server:0" \
    --wait --timeout 5m
fi
mkdir -p "$HOME/.kube" && k3d kubeconfig get flux-test > "$KUBECONFIG" && chmod 600 "$KUBECONFIG"
kubectl get nodes -o wide
flux check --pre
# Contrôleurs strictement nécessaires : source (lit Git) + kustomize (applique les manifests)
flux install --components=source-controller,kustomize-controller
flux check
kubectl -n flux-system get pods

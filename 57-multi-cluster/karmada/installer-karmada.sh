#!/usr/bin/env bash
# Activité 10, partie 55 (étape 277) : Karmada.
# - plan de contrôle Karmada installé DANS cluster-2 (k3d), pour économiser la RAM de la VM
# - deux clusters membres (mode push) : k3s-principal et cluster-2
# - fichiers sensibles (PKI, kubeconfigs) dans ~/.karmada et ~/.kube : jamais dans Git
set -euo pipefail

VM_IP="${VM_IP:-10.0.2.15}"
HOST_KCFG="$HOME/.kube/cluster-2.yaml"
KDATA="$HOME/.karmada"
KA="$KDATA/karmada-apiserver.config"
K3S_IP_KCFG="$HOME/.kube/k3s-principal-ip.yaml"

# 1. CLI karmadactl
if ! command -v karmadactl >/dev/null; then
  curl -fsSL https://raw.githubusercontent.com/karmada-io/karmada/master/hack/install-cli.sh | sudo bash
fi
karmadactl version

# 2. Plan de contrôle (etcd, karmada-apiserver, scheduler, controller-manager, webhook…) dans cluster-2
if [ ! -f "$KA" ]; then
  mkdir -p "$KDATA"
  karmadactl init --kubeconfig "$HOST_KCFG" \
    --karmada-data "$KDATA" --karmada-pki "$KDATA/pki" \
    --etcd-storage-mode hostPath
fi
chmod -R go-rwx "$KDATA"

# 3. kubeconfig du K3s principal joignable depuis les pods de cluster-2 (127.0.0.1 -> IP de la VM)
kubectl config view --raw --minify --flatten --context default > "$K3S_IP_KCFG"
sed -i -E "s#server: https://127\.0\.0\.1:6443#server: https://${VM_IP}:6443#" "$K3S_IP_KCFG"
chmod 600 "$K3S_IP_KCFG"

# 4. Rattacher les deux clusters membres
karmadactl join k3s-principal --kubeconfig "$KA" --cluster-kubeconfig "$K3S_IP_KCFG" || true
karmadactl join cluster-2     --kubeconfig "$KA" --cluster-kubeconfig "$HOST_KCFG"   || true

echo "--- vérification"
kubectl --kubeconfig "$HOST_KCFG" -n karmada-system get pods
kubectl --kubeconfig "$KA" get clusters
free -h

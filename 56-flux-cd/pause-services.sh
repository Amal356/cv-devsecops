#!/usr/bin/env bash
# Inverse de ~/reprendre-services.sh : libère la RAM de la VM pendant l'activité 10.
# Rien n'est supprimé : seulement mis à 0 replica / arrêté. Relance : ~/reprendre-services.sh (+ lignes en bas).
for d in $(kubectl -n monitoring get deploy,statefulset -o name | grep -Ei 'loki|tempo|grafana|alloy'); do kubectl -n monitoring scale $d --replicas=0; done
for p in $(kubectl -n monitoring get prometheus -o name); do kubectl -n monitoring patch $p --type merge -p '{"spec":{"replicas":0}}'; done
kubectl -n keycloak scale deploy keycloak --replicas=0
docker stop portfolio-nextjs >/dev/null 2>&1 && echo "portfolio-nextjs (Backstage) arrêté"
if systemctl is-active --quiet jenkins; then sudo systemctl stop jenkins && echo "Jenkins arrêté"; fi
sleep 20
free -h
# Pour tout relancer plus tard :
#   ~/reprendre-services.sh && sudo systemctl start jenkins && docker start portfolio-nextjs

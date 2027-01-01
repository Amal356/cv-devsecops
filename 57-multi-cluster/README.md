# Activité 10 – Partie 55 : multi-cluster avec Argo CD ApplicationSet et Karmada (étapes 274 à 277)

> **État :** étapes 274 à 277 terminées.
> - Un **second cluster K3s** a été ajouté.
> - Le Portfolio est déployé sur **les deux clusters** de deux manières : avec **Argo CD** (Applications, puis un seul **ApplicationSet**), puis avec **Karmada** (PropagationPolicy + OverridePolicy).

| Fichier | Contenu |
| :--- | :--- |
| [`creer-cluster-2.sh`](creer-cluster-2.sh) | cluster k3d `cluster-2` : API publiée sur `10.0.2.15:6550` (IP de la VM dans le certificat), kubeconfig séparé |
| [`app/base/`](app/base/) | le Portfolio commun : Namespace `portfolio-multi` (PSS *restricted*), nginx non-root, Service NodePort, ConfigMap générée |
| [`app/overlays/in-cluster/`](app/overlays/in-cluster/), [`app/overlays/cluster-2/`](app/overlays/cluster-2/) | un overlay par cluster : texte de `/cluster.txt` et NodePort (30090 / 30080) |
| [`argocd/275-applications.yaml`](argocd/275-applications.yaml) | étape 275 : deux Applications écrites à la main |
| [`argocd/276-applicationset.yaml`](argocd/276-applicationset.yaml) | étape 276 : un ApplicationSet, générateur `clusters` |
| [`karmada/installer-karmada.sh`](karmada/installer-karmada.sh) | étape 277 : `karmadactl`, plan de contrôle Karmada dans `cluster-2`, rattachement des 2 membres |
| [`karmada/portfolio/`](karmada/portfolio/) | le Portfolio pour Karmada : ressources Kubernetes normales + `PropagationPolicy` + 2 `OverridePolicy` |
| [`preuves/`](preuves/) | sorties de la création du cluster, de `argocd cluster add` et de l'installation de Karmada |

```text
                                VM ubuntu-server-26 (10.0.2.15)
 ┌──────────────────────────────────────────────┐        ┌──────────────────────────────────────────────┐
 │ K3s principal (« in-cluster » / k3s-principal)│        │ cluster-2 (k3d, API 10.0.2.15:6550)           │
 │                                              │  push  │                                              │
 │  argocd : ApplicationSet portfolio-multi-… ──┼───────►│  portfolio-multi   : Portfolio (Argo CD) :30080│
 │  portfolio-multi   : Portfolio (Argo CD) :30090       │  karmada-system    : plan de contrôle Karmada │
 │  portfolio-karmada : Portfolio (Karmada) :30091 ◄─────┼── karmada-controller-manager (push)         │
 │                                              │        │  portfolio-karmada : Portfolio (Karmada) :30082│
 └──────────────────────────────────────────────┘        └──────────────────────────────────────────────┘
```

## Étape 274 – Créer un second cluster K3s

- [`creer-cluster-2.sh`](creer-cluster-2.sh) commence par supprimer le cluster `flux-test` de la partie 54, pour récupérer sa RAM. Il crée ensuite **`cluster-2`** (K3s v1.35.5, 1 serveur, sans Traefik ni metrics-server) :
  - l'API est publiée sur `0.0.0.0:6550`, avec `--tls-san=10.0.2.15` : les pods du K3s principal, donc Argo CD, peuvent la joindre par l'IP de la VM ;
  - le kubeconfig est **séparé** (`~/.kube/cluster-2.yaml`, droits `600`) : il n'est jamais fusionné dans le kubeconfig par défaut, **jamais commité** ;
  - le port 30080 du cluster est publié sur **30081** de la VM.
- **Avant la création** : disque libéré de 6,5 G à **11 G** (cache de build Docker, anciens journaux), RAM de 3,3 à **3,9 Gi** disponibles (`pause-services.sh` de la partie 54).
- **Enregistrement dans Argo CD** avec `argocd cluster add k3d-cluster-2 --name cluster-2 --label portfolio=oui --core` ([preuve](preuves/274-argocd-cluster-add.txt)) :
  - `--core` passe par le kubeconfig, donc **aucun mot de passe Argo CD** n'est saisi ;
  - on utilise un kubeconfig temporaire qui fusionne les deux clusters, pour ne pas modifier celui par défaut ;
  - Argo CD crée dans `cluster-2` un ServiceAccount `argocd-manager` et garde son jeton dans un Secret du namespace `argocd`, rien dans Git ;
  - `argocd cluster list` : `in-cluster` (v1.34.12) et `cluster-2` (v1.35.5), tous les deux **Successful**.

## Étape 275 – Déployer l'application sur les deux clusters

Le Portfolio est écrit **une fois** dans `app/base`. Chaque cluster a un overlay Kustomize **portant son nom Argo CD**, qui ne change que deux choses : le texte de `/cluster.txt` (pour savoir quel cluster répond) et le NodePort.

[`argocd/275-applications.yaml`](argocd/275-applications.yaml) déclare **deux Applications** : même dépôt, même politique (`automated`, `prune`, `selfHeal`), mais une destination différente (`https://kubernetes.default.svc` et `https://10.0.2.15:6550`).

| Cluster | Application | Déploiement | `curl …/cluster.txt` |
| :--- | :--- | :--- | :--- |
| K3s principal | `multi-in-cluster` : Synced / Healthy | `1/1`, NodePort 30090 | *Portfolio servi par : K3s principal (ubuntu-server-26)* |
| cluster-2 | `multi-cluster-2` : Synced / Healthy | `1/1`, NodePort 30080 (30081 sur la VM) | *Portfolio servi par : cluster-2 (k3d, API 10.0.2.15:6550)* |

![Le Portfolio déployé sur les deux clusters](screenshots/275-deux-clusters-deployes.png)

## Étape 276 – Un seul ApplicationSet pour tous les clusters

[`argocd/276-applicationset.yaml`](argocd/276-applicationset.yaml) remplace les deux Applications :

- **générateur `clusters: {}`** : une Application par cluster connu d'Argo CD, `in-cluster` compris ;
- **template** : `name: multi-{{ .name }}`, `path: 57-multi-cluster/app/overlays/{{ .name }}`, `server: {{ .server }}`.

Passage sans coupure :
1. Les deux Applications n'avaient **pas de finalizer** (`finalizers=` vide) : les supprimer laisse leurs ressources en place.
2. Une fois l'ApplicationSet appliqué, il **régénère** `multi-in-cluster` et `multi-cluster-2`, Synced / Healthy, avec `ownerReferences` = `portfolio-multi-cluster`.
3. L'**AGE** des déploiements continue de monter (4m36s → 5m6s) : les pods n'ont jamais été recréés.

![Applications générées par l'ApplicationSet](screenshots/276-applicationset-genere.png)

> **Ce que ça apporte :** pour ajouter un troisième cluster, il suffit de `argocd cluster add` et d'un overlay du même nom. Aucune Application n'est à écrire. Une Application supprimée à la main est recréée par l'ApplicationSet, qui fait autorité.

Code fusionné par la PR [#65](https://github.com/Amal356/cv-devsecops/pull/65) ([capture](screenshots/276-pr-65-fusionnee.png)).

## Étape 277 – Karmada

### Installation

[`karmada/installer-karmada.sh`](karmada/installer-karmada.sh) fait trois choses :
1. il installe `karmadactl` ;
2. il lance `karmadactl init` **dans `cluster-2`**, qui sert de « cluster hôte » pour économiser la RAM de la VM. Les clés et le kubeconfig de Karmada vont dans `~/.karmada`, hors du dépôt ;
3. il rattache deux **clusters membres en mode Push** : `k3s-principal` et `cluster-2`.

Résultat : 7 pods en `karmada-system` (etcd, karmada-apiserver, aggregated-apiserver, kube-controller-manager, karmada-controller-manager, scheduler, webhook) et **~0,4 Gi** de RAM en plus ([capture](screenshots/277-karmada-installe.png), [preuve](preuves/277-installation-karmada.txt)).

### Le Portfolio via Karmada

On applique **une fois**, sur l'**API de Karmada** (pas sur un cluster) :

```bash
kubectl --kubeconfig ~/.karmada/karmada-apiserver.config apply -k 57-multi-cluster/karmada/portfolio
```

| Objet | Rôle |
| :--- | :--- |
| Namespace, ConfigMap, Deployment, Service | des manifestes **Kubernetes ordinaires** : Karmada les garde comme « modèles » |
| [`PropagationPolicy portfolio`](karmada/portfolio/propagation-policy.yaml) | **où** : les 3 ressources vers `k3s-principal` et `cluster-2`, `replicaSchedulingType: Duplicated` (1 replica par cluster) |
| [`OverridePolicy portfolio`](karmada/portfolio/override-policy.yaml) | **comment**, sur le ConfigMap : texte de `cluster.txt` propre à chaque cluster |
| [`OverridePolicy portfolio-nodeport`](karmada/portfolio/override-policy.yaml) | **comment**, sur le Service, seulement pour cluster-2 : NodePort 30082, parce que 30080 y est déjà pris par l'Application Argo CD |

Karmada crée une **ResourceBinding** par ressource (le résultat de la planification), puis un **Work** par ressource et par cluster, dans `karmada-es-<cluster>` (ce qui est réellement poussé).

Résultat final :
- 3 ResourceBindings `FULLYAPPLIED True` ;
- 4 Work `APPLIED True` par cluster ;
- sur l'API Karmada, le déploiement affiche `2/1` : 1 replica demandé, **dupliqué** sur 2 clusters ;
- les `curl` répondent *« K3s principal, via Karmada »* (30091) et *« cluster-2, via Karmada »* (30082).

![Portfolio propagé par Karmada sur les deux clusters](screenshots/277-karmada-portfolio-propage.png)

### Quatre problèmes rencontrés et corrigés

| # | Symptôme | Cause | Correction |
| :--- | :--- | :--- | :--- |
| 1 | `cluster-2` en `READY False`, `ClusterNotReachable` ([capture](screenshots/277-karmada-cluster-2-injoignable.png)) | Karmada tourne **dans** cluster-2 et joignait sa propre API par `10.0.2.15:6550`, le port publié par Docker sur la VM. Repasser par un port publié depuis le même réseau Docker (*hairpin*) est bloqué par les règles iptables de Docker. | `kubectl patch cluster cluster-2` → `apiEndpoint: https://172.21.0.2:6443`, l'IP interne du nœud, déjà dans le certificat K3s ; `READY True` ([capture](screenshots/277-karmada-cluster-2-ready.png)) |
| 2 | Service jamais appliqué, ConfigMap absente de cluster-2 ; événement `SyncWorkFailed: doc is missing path: /data/cluster.txt` ([capture](screenshots/277-karmada-erreur-override.png)) | la première OverridePolicy ciblait **ConfigMap et Service avec les mêmes règles** : un chemin JSON absent de la ressource fait échouer **toute** la propagation de cette ressource | **une OverridePolicy par type de ressource** (`portfolio` pour le ConfigMap, `portfolio-nodeport` pour le Service) |
| 3 | pod de cluster-2 resté `0/1` : `MountVolume.SetUp failed … configmap "portfolio-site" not found` | le pod a été créé **avant** l'arrivée du ConfigMap, et le kubelet espace ses nouvelles tentatives | pod supprimé, le Deployment en recrée un qui démarre tout de suite (`1/1`) |
| 4 | PR #66 bloquée : check **`secrets`** (Gitleaks) en échec, règle `generic-api-key` (lignes 117 et 121 de la preuve) | la sortie de `karmadactl init` imprime une commande **d'exemple** `karmadactl register … --token … --discovery-token-ca-cert-hash sha256:…` au format d'un vrai *bootstrap token* | valeurs **masquées** dans [la preuve](preuves/277-installation-karmada.txt) (`<jeton-exemple-masqué>`) ; Gitleaks local puis CI : `no leaks found`. On masque plutôt que d'ajouter une exception : une vraie fuite au même format serait aussi bloquée |

> Le premier essai, partiellement réussi, est conservé ici : [capture](screenshots/277-karmada-premier-essai.png).

## ApplicationSet ou Karmada ?

| Critère | Argo CD ApplicationSet | Karmada |
| :--- | :--- | :--- |
| **Nature** | un **générateur d'Applications GitOps** : il produit une Application Argo CD par cluster / dossier / élément de liste | un **plan de contrôle multi-cluster** : une API Kubernetes fédérée qui planifie et propage les ressources vers des membres |
| **Source de vérité** | **Git** : chaque Application réconcilie un chemin du dépôt (pull depuis Git, dérive corrigée par `selfHeal`) | l'**API de Karmada** (son etcd) : il faut y appliquer les manifestes (`kubectl apply`, ou Argo CD qui cible Karmada) |
| **Ce qu'on écrit** | 1 `ApplicationSet` (générateur + template) + un overlay Kustomize / des values Helm par cluster | les manifestes **inchangés** + `PropagationPolicy` (où) + `OverridePolicy` (comment) |
| **Choix des clusters** | générateurs : `clusters` (avec `selector` sur les labels), `list`, `git`, `matrix`, `merge`… | `clusterAffinity` (noms, labels, champs : région, fournisseur…), `spreadConstraints`, tolérances |
| **Variantes par cluster** | Kustomize / Helm côté Git : lisible et versionné | `OverridePolicy` côté plan de contrôle : JSON patch, image, args, labels… ; une erreur de chemin bloque la propagation (vécu ici) |
| **Répartition des replicas** | aucune : chaque cluster reçoit ce que dit son overlay | **planificateur** : `Duplicated` (copie complète) ou `Divided` (10 replicas répartis selon poids ou capacité), reprogrammation si un cluster tombe |
| **Statut global** | par Application, dans l'UI Argo CD (Synced / Healthy) | **agrégé** sur la ressource fédérée (ici `2/1`), plus ResourceBinding et Work par cluster |
| **Connexion aux clusters** | Argo CD **pousse** depuis le cluster central : ServiceAccount `argocd-manager` + jeton dans un Secret | mode **Push** (utilisé ici) ou **Pull** (un `karmada-agent` dans chaque membre : aucun accès entrant nécessaire) |
| **Coût / complexité** | un contrôleur de plus dans Argo CD, déjà installé | un plan de contrôle entier (7 pods, etcd, CRD, certificats) à maintenir et sauvegarder |
| **Cas d'usage** | déployer **les mêmes applications GitOps** sur N clusters ou environnements | **haute disponibilité et bascule** entre clusters, répartition de charge, placement par région ou capacité, vue unifiée d'une flotte |

**Ce que montre ce TP :**

- **ApplicationSet** reste dans le modèle GitOps de la partie 41 : tout est dans Git, revu par PR, et chaque cluster a son overlay. Il est simple, mais « statique » : il ne sait pas déplacer une charge si un cluster tombe.
- **Karmada** ajoute une vraie **couche de planification** au-dessus des clusters. On écrit des manifestes normaux et des politiques, et il décide où les placer et agrège leur état. En échange, il faut un plan de contrôle supplémentaire, et des problèmes réseau ou d'override plus délicats à diagnostiquer (les incidents ci-dessus).
- Les deux outils se **combinent** : Argo CD peut enregistrer l'API Karmada comme un « cluster » et y synchroniser le dossier `karmada/portfolio`. Git reste la source de vérité, et Karmada se charge du placement.

**Recommandation :**
- pour quelques clusters qui reçoivent les mêmes applications, avec de petites différences → **ApplicationSet** (notre choix pour la chaîne GitOps) ;
- quand il faut **répartir, basculer ou placer** des charges sur une flotte de clusters (multi-région, multi-cloud) → **Karmada**, piloté lui-même par Argo CD depuis Git.

## Nettoyage (à la fin de l'activité 10)

```bash
kubectl -n argocd delete applicationset portfolio-multi-cluster     # supprime les Applications multi-*
kubectl delete ns portfolio-multi portfolio-karmada                # namespaces restés dans le K3s principal
argocd cluster rm https://10.0.2.15:6550 --core                     # avec KUBECONFIG=~/.kube/multi.yaml
k3d cluster delete cluster-2
rm -rf ~/.karmada ~/.kube/cluster-2*.yaml ~/.kube/k3s-principal-ip.yaml ~/.kube/multi.yaml
```

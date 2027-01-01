# Activité 10 – Partie 54 : Flux CD et comparaison avec Argo CD (étapes 271 à 273)

> **État :** étapes 271 à 273 terminées.
> - Flux est installé dans un **cluster de test séparé** (k3d), distinct du K3s principal où tourne Argo CD.
> - Flux déploie un Portfolio simple **depuis ce dépôt GitHub** : aucun `kubectl apply` de l'application.

| Fichier | Contenu |
| :--- | :--- |
| [`installer-k3d-flux.sh`](installer-k3d-flux.sh) | création du cluster `flux-test` (k3d) avec un kubeconfig à part, installation de la CLI et des contrôleurs Flux |
| [`flux/source-et-kustomization.yaml`](flux/source-et-kustomization.yaml) | `GitRepository` (quoi surveiller) + `Kustomization` (quoi appliquer, toutes les minutes) |
| [`app/`](app/) | le Portfolio : Namespace (PSS *restricted*), Deployment nginx non-root, Service NodePort 30080, ConfigMap générée depuis `site/` |
| [`pause-services.sh`](pause-services.sh) | met en pause l'observabilité, Keycloak, Jenkins et Backstage pour libérer la RAM de la VM (rien n'est supprimé) |
| [`preuves/271-installation.txt`](preuves/271-installation.txt) | sortie complète de l'installation |

```text
 GitHub : Amal356/cv-devsecops (public)          VM ubuntu-server-26
 ┌─────────────────────────────┐                  ┌────────────────────────────────────────────────┐
 │ main                        │   Flux TIRE      │ K3s principal (~/.kube/config) : Argo CD, apps │
 │  └─ 56-flux-cd/app/         │ ◄─────────────── │                                                │
 │      deployment.yaml …      │  toutes les 1 min│ k3d « flux-test » (~/.kube/flux-test.yaml)      │
 └─────────────────────────────┘                  │  flux-system : source-controller               │
                                                  │                kustomize-controller            │
                                                  │  portfolio-flux : portfolio (nginx) :30080      │
                                                  └────────────────────────────────────────────────┘
```

## Étape 271 – Installer Flux dans un cluster de test

- **Cluster isolé** : `k3d cluster create flux-test` (K3s v1.35.5 dans Docker, 1 serveur, sans Traefik ni metrics-server).
  - Son kubeconfig est **séparé** (`~/.kube/flux-test.yaml`) : une erreur ne peut pas toucher le cluster principal.
  - Chaque terminal commence par `export KUBECONFIG=~/.kube/flux-test.yaml`.
- **Flux v2.9.6** : `flux check --pre`, puis `flux install --components=source-controller,kustomize-controller`.
  - On installe seulement les deux contrôleurs utiles (pas de Helm, d'alertes ni d'automatisation d'images), pour économiser la RAM.
  - On a choisi `flux install` plutôt que `flux bootstrap`, pour **ne créer aucun jeton GitHub** : le dépôt est public et Flux ne fait que le lire.
- **RAM** : avant l'installation, [`pause-services.sh`](pause-services.sh) a libéré la mémoire (2,4 Gi → 4,4 Gi disponibles).

![Flux installé](screenshots/271-flux-installe.png)

## Étape 272 – Déployer le Portfolio avec Flux

Flux repose sur deux objets ([`flux/source-et-kustomization.yaml`](flux/source-et-kustomization.yaml)) :

| Objet | Rôle | Réglages |
| :--- | :--- | :--- |
| `GitRepository cv-devsecops` | télécharge la branche `main` | `interval: 1m`, `ignore` : seulement `/56-flux-cd/app/` (le dépôt entier fait ~30 Mo) |
| `Kustomization portfolio` | applique `./56-flux-cd/app` dans le cluster | `interval: 1m`, `prune: true` (ce qui sort de Git sort du cluster), `wait: true`, `timeout: 2m` |

Résultat :
- source et Kustomization `READY True` sur `main@sha1:3b93a647` ;
- pod `Running`, service `NodePort 80:30080` ;
- `curl localhost:30080` renvoie *Amal Jemli – DevSecOps Portfolio*.

![Portfolio déployé par Flux](screenshots/272-flux-deploie-portfolio.png)

### Trois démonstrations GitOps

| Démo | Action | Ce que fait Flux | Capture |
| :--- | :--- | :--- | :--- |
| **1. Dérive** | `kubectl scale --replicas=3` à la main | réconciliation → retour à **1/1**, l'état déclaré dans Git | [272-flux-derive](screenshots/272-flux-derive.png) |
| **2. Suspend / resume** | `flux suspend`, puis scale à 2 à la main | pendant la suspension (`SUSPENDED True`), le 2/2 **reste** plus d'une minute ; après `flux resume` → **1/1** | [272-flux-suspend-resume](screenshots/272-flux-suspend-resume.png) |
| **3. Changement par Git** | PR [#62](https://github.com/Amal356/cv-devsecops/pull/62) : `replicas: 1 → 2`, « Squash and merge » | en moins d'une minute, sans aucun `kubectl` : **1/2 → 2/2** | [branche](screenshots/272-flux-branche-replicas-2.png), [PR fusionnée](screenshots/272-pr-62-replicas-2-fusionnee.png), [cluster](screenshots/272-flux-changement-git.png) |

![Changement appliqué par Flux après la PR](screenshots/272-flux-changement-git.png)

> **À retenir :**
> - Git est la **seule source de vérité** : une modification manuelle est annulée à la réconciliation suivante.
> - Le seul moyen durable de changer le cluster est une **PR**, donc un changement revu, tracé et réversible (`git revert`).
> - `flux suspend` sert de « pause maintenance » explicite, elle aussi visible dans `flux get`.

## Étape 273 – Argo CD ou Flux ?

Argo CD est utilisé depuis la partie 41 sur le K3s principal, et Flux dans cette partie sur le cluster de test.

| Critère | Argo CD | Flux |
| :--- | :--- | :--- |
| **Architecture** | une application avec serveur API, repo-server, application-controller, Redis et **interface web** | un ensemble de **contrôleurs** Kubernetes indépendants (source, kustomize, helm, notification, image), sans serveur central |
| **Installation** | manifeste ou chart Helm ; ~7 pods (server, repo-server, controller, Redis, Dex, ApplicationSet, notifications) | `flux install` (ou `bootstrap`) ; ici **2 pods**, on choisit les composants |
| **Objet principal** | `Application` (source + destination + politique de sync), `AppProject` pour cloisonner | `GitRepository` / `OCIRepository` / `HelmRepository` (source) + `Kustomization` / `HelmRelease` (application) |
| **Interface** | **UI web riche** : arbre des ressources, diff, logs, bouton *Sync* / *Rollback* | **CLI** (`flux get`, `flux reconcile`) et `kubectl` ; UI seulement via des projets tiers (Weave GitOps, Capacitor) |
| **Synchronisation et dérive** | *auto-sync* optionnel, `selfHeal` et `prune` à activer ; sinon l'application est marquée *OutOfSync* | réconciliation **toujours active** à chaque `interval` ; `prune` par Kustomization ; `flux suspend` pour une pause explicite |
| **Helm et Kustomize** | Helm rendu en manifestes par Argo CD (`helm template`) : pas de release Helm dans le cluster | `HelmRelease` : **vraie release Helm** (historique, `helm rollback`, tests) ; Kustomize natif |
| **Multi-cluster** | **un Argo CD central** pilote plusieurs clusters, génération par `ApplicationSet` (partie 55) | **un Flux par cluster**, chacun tire sa configuration depuis Git (modèle décentralisé) |
| **Accès et sécurité** | SSO (OIDC, Dex), RBAC propre à Argo CD, projets ; l'UI est une surface exposée à protéger | aucun service exposé ; les **RBAC Kubernetes** s'appliquent (`serviceAccountName`, multi-tenant par namespace) ; vérification des signatures Cosign des sources OCI |
| **Automatisation des images** | Argo CD Image Updater (projet séparé) | contrôleurs `image-reflector` et `image-automation` intégrés : Flux peut committer le nouveau tag dans Git |
| **Ressources (ce TP)** | plus lourd (Redis, repo-server, UI) | léger : deux contrôleurs, adaptés à une VM avec peu de RAM |

**Ce que montre ce TP :**

- Les deux outils appliquent **les mêmes principes GitOps** : déclaratif, versionné dans Git, tiré par le cluster, réconcilié en continu. Les manifestes de `app/` pourraient être servis par l'un ou l'autre sans modification.
- **Argo CD** est plus visuel : l'UI montre l'état, les différences et l'historique, idéal pour une équipe qui apprend ou pour les revues. C'est aussi un point d'administration central.
- **Flux** est plus « Kubernetes natif » : tout est un CRD, il n'y a rien à exposer, il est léger et se compose facilement. Il convient bien à l'automatisation, aux clusters nombreux ou petits, et au bootstrap de plateforme.

**Recommandation :**
- pour une équipe qui veut **voir et piloter** ses déploiements dans une interface, avec un point central pour plusieurs clusters → **Argo CD** (notre choix pour la chaîne principale, parties 41 à 43) ;
- pour une plateforme **sans interface à exposer**, un cluster par environnement et les vraies releases Helm → **Flux** ;
- dans tous les cas, un **seul** outil GitOps doit gérer une ressource donnée : c'est pour cela que Flux tourne ici dans un cluster séparé.

## Nettoyage (à la fin de l'activité 10)

```bash
k3d cluster delete flux-test && rm -f ~/.kube/flux-test.yaml
~/reprendre-services.sh && sudo systemctl start jenkins && docker start portfolio-nextjs
```

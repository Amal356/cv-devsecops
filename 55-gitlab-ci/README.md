# Activité 10 – Partie 53 : GitLab CI/CD et comparaison avec Jenkins et GitHub Actions (étapes 269 et 270)

> **État :** étapes 269 et 270 terminées. Une partie du pipeline Jenkins (tests, scans de sécurité, build, scan d'image, publication) est reproduite dans [`.gitlab-ci.yml`](../.gitlab-ci.yml), exécutée sur une copie du dépôt (`gitlab.com/amalyousef356/cv-devsecops`, privé) par **notre propre runner** installé sur la VM.

| Fichier | Contenu |
| :--- | :--- |
| [`../.gitlab-ci.yml`](../.gitlab-ci.yml) | pipeline GitLab : 5 stages, 7 jobs, `needs`, `rules`, cache, artefacts |
| [`installer-runner.sh`](installer-runner.sh) | installation de GitLab Runner et enregistrement (executor docker) ; jeton saisi au clavier, jamais affiché |

```text
 gitlab.com (projet privé)                              VM ubuntu-server-26
 ┌──────────────────────────────┐   le runner interroge  ┌──────────────────────────────┐
 │ .gitlab-ci.yml               │ ◄──────────────────── │ gitlab-runner (service)      │
 │ merge request / push main    │   (modèle pull :       │ executor docker, tag « lab » │
 │ registre de conteneurs       │    aucun port ouvert)  │ 1 conteneur jetable par job  │
 └──────────────────────────────┘                        └──────────────────────────────┘
```

## Étape 269 – Reproduire le pipeline avec GitLab CI/CD

### Le runner auto-hébergé

- **Instance runners désactivés** : aucun job ne part sur les runners partagés de GitLab, tout s'exécute sur la VM ([capture](screenshots/269-instance-runners-desactives.png)).
- Runner **de projet** `lab-runner-cv-devsecops`, tag **`lab`**, executor **docker** : chaque job tourne dans un conteneur créé pour lui puis supprimé.
- **Modèle pull** : le runner interroge GitLab en HTTPS sortant ; la VM n'expose aucun port.

![Runner en ligne](screenshots/269-runner-en-ligne.png)

> **Incident de sécurité traité :** la commande `gitlab-runner list` affiche le **jeton complet** des runners. Le jeton de l'ancien runner du TP11, apparu dans un terminal, a été **révoqué** (runner supprimé dans GitLab, puis `gitlab-runner verify --delete`) et remplacé par un runner neuf. À retenir : ne jamais lancer `gitlab-runner list` pendant une capture ou un partage d'écran.

### Le pipeline

| Stage | Job | Équivalent Jenkins | Outil |
| :--- | :--- | :--- | :--- |
| test | `test-api` | 2. Tests API | Jest (`npm test`), cache npm par `package-lock.json` |
| security | `secrets-gitleaks` | Gitleaks | Gitleaks + `.gitleaks.toml`, rapport en artefact |
| security | `sast-semgrep` | Semgrep | règles `p/javascript`, `p/dockerfile`, `p/owasp-top-ten`, bloque sur ERROR |
| security | `deps-npm-audit` | npm audit | bloque sur une vulnérabilité **critique** |
| build | `build-api` | 4. Build des images | image taguée avec le **SHA court** du commit |
| scan | `scan-trivy` | 5. Trivy | bloque sur une CVE **critique corrigeable** |
| publish | `publish-api` | (push Harbor) | registre GitLab, **branche par défaut seulement** (`rules`) |

- Les trois scans ont `needs: []` : ils démarrent **en même temps** que les tests (graphe de dépendances, pas seulement des stages en file).
- `workflow: rules` : le pipeline tourne sur les **merge requests** et sur **main**, pas sur chaque branche poussée.
- Publication avec **`CI_JOB_TOKEN`** : jeton éphémère fourni par GitLab pour la durée du job, aucun secret stocké dans le projet.

### Premier pipeline : bloqué par la sécurité (c'est le but)

![Pipeline 1 bloqué](screenshots/269-pipeline-1-bloque-par-securite.png)

1. **`deps-npm-audit`** : une **CVE critique** publiée après l'activité 9 touchait `cross-spawn` 7.0.6 (dépendance transitive de l'API, GHSA-ghv9-86vm-4v8m). Correction : `npm update cross-spawn` → **7.1.2**, compatible (`^7.0.6`), seul `package-lock.json` change. ([capture](screenshots/269-npm-audit-cve-critique.png))
2. **`sast-semgrep`** : ce n'était pas une faille mais une **différence d'environnement**. L'image `semgrep/semgrep` définit `SEMGREP_IN_DOCKER`, pensée pour `docker run -v $PWD:/src` (comme dans Jenkins) ; dans un job GitLab, le code est dans `$CI_PROJECT_DIR`, donc Semgrep réclamait `/src`. Correction : `unset SEMGREP_IN_DOCKER`. ([capture](screenshots/269-semgrep-erreur-docker.png))

Les stages build et scan ne se sont pas lancés : la **quality gate** a empêché de construire une image à partir d'un code non conforme.

### Pipeline vert, puis publication sur main

| Merge request (6 jobs) | Branche `main` (7 jobs, avec publication) |
| :---: | :---: |
| ![MR verte](screenshots/269-pipeline-2-vert.png) | ![Main](screenshots/269-pipeline-main-publication.png) |

![Image dans le registre GitLab](screenshots/269-registre-gitlab.png)

L'image `registry.gitlab.com/amalyousef356/cv-devsecops/api:0d9f81bf` (154 Mo) est publiée ; le tag est le SHA du commit, comme dans Jenkins.

## Étape 270 – Jenkins, GitHub Actions et GitLab CI/CD

| Critère | Jenkins | GitHub Actions | GitLab CI/CD |
| :--- | :--- | :--- | :--- |
| **Configuration** | `Jenkinsfile` en Groovy (déclaratif ou scripté) ; plugins et outils configurés aussi dans l'interface | `.github/workflows/*.yml`, plusieurs workflows ; logique réutilisable via les **Actions** du Marketplace | un seul `.gitlab-ci.yml` (+ `include`), `stages`, `needs`, `rules`, templates fournis par GitLab |
| **Runners / exécution** | serveur Jenkins **à héberger** (ici sur la VM) + agents, ou agents Docker par stage | runners **hébergés par GitHub** (gratuits pour dépôt public) ou **auto-hébergés** (ARC dans K3s, partie 52) | runners partagés de GitLab ou **auto-hébergés** (ici, executor docker) ; modèle **pull**, aucun port entrant |
| **Secrets** | **Credentials** chiffrés par Jenkins, injectés par `withCredentials`, masqués (`****`) | **Secrets** de dépôt / environnement, masqués ; **OIDC** (`id-token: write`) pour des jetons éphémères | **variables CI/CD** *masquées* et *protégées* (seulement sur branches protégées) ; `CI_JOB_TOKEN` éphémère ; OIDC (`id_tokens`) |
| **Sécurité** | à construire soi-même : outils lancés en conteneurs (Gitleaks, Semgrep, Trivy…), plugins à tenir à jour (surface d'attaque fréquente) | CodeQL, Dependabot, secret scanning + push protection intégrés ; `permissions:` minimales ; Actions **épinglées par SHA** | templates SAST, Secret Detection, Dependency Scanning intégrés (tableau de bord en offre Ultimate) ; ici scanners lancés comme dans Jenkins |
| **Maintenance** | la plus lourde : mises à jour de Jenkins, de Java et des **plugins**, sauvegarde de `JENKINS_HOME`, disque | quasi nulle avec runners hébergés ; pour l'auto-hébergé, mettre à jour ARC / l'image runner | faible sur gitlab.com ; mettre à jour le binaire `gitlab-runner` et nettoyer les images Docker du runner |
| **Intégration Git** | externe : webhook ou **scan périodique** (VM non joignable), plugin GitHub / Multibranch pour les PR | **native** à GitHub : PR, checks obligatoires, rulesets, releases | **native** à GitLab : merge requests, pipeline de MR, registre de conteneurs, environnements dans le même produit |

**Ce que montre ce TP :**

- Le **même pipeline** s'exprime dans les trois outils ; les scanners sont identiques, seule l'orchestration change.
- **Jenkins** donne le plus de contrôle (tout est sur la VM), au prix de la maintenance et d'une intégration Git indirecte.
- **GitHub Actions** et **GitLab CI/CD** intègrent forge, CI, secrets et registre ; ils sont plus simples à démarrer.
- Leurs runners **auto-hébergés** apportent les mêmes risques que Jenkins : runner partagé, socket Docker monté (équivalent root sur la VM), jetons. Il faut donc des runners dédiés, éphémères et à moindre privilège.

**Recommandation :**

- Une équipe déjà sur GitHub garde **GitHub Actions**.
- Une organisation qui veut **un seul produit** (forge, CI, registre, sécurité), éventuellement auto-hébergé, choisit **GitLab**.
- **Jenkins** reste pertinent pour des besoins très spécifiques ou un existant important.

> Limite assumée : le runner monte `/var/run/docker.sock` pour construire et scanner l'image, comme Jenkins sur la même VM. Un job peut donc piloter Docker sur l'hôte. Projet privé, runner dédié au projet et tag `lab` limitent le risque. En production, on construirait sans privilège (BuildKit rootless, Buildah) ou avec un runner Kubernetes éphémère.

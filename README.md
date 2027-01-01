# DevSecOps Portfolio – Amal Jemli

Dépôt GitHub : https://github.com/Amal356/cv-devsecops

## Sommaire

### Activité 1 – Mise en place, portfolio, Docker, Vagrant

- [Étape 1 – Ubuntu Server 26.04 et accès SSH sécurisé](01-ubuntu-ssh/README.md)
- [Étape 2 – Test SSH depuis la machine physique](02-test-ssh/README.md)
- [Étape 3 – Installation de Docker](03-docker/README.md)
- [Étape 4 – Installation de Jenkins](04-jenkins/README.md)
- [Étape 5 – Mini CV One Page](#étape-5--mini-cv-one-page) (ci-dessous)
- [Étape 6 – Push GitHub via SSH](06-github-ssh/README.md)
- [Étapes 7 à 14 – DevSecOps Portfolio et Docker](#étape-7--évolution-vers-un-devsecops-portfolio) (ci-dessous)
- [Étapes 15 à 17 – Vagrant](07-vagrant/README.md)

### Activité 2 – Next.js et premier pipeline Jenkins

- [Étapes 18 à 21 – Portfolio Next.js](08-nextjs/README.md)
- [Étapes 22 à 24 – Pipeline Jenkins](09-jenkins-pipeline/README.md)

### Activité 3 – Ansible, API Express, Docker Compose

- [Étapes 25 à 28 – Automatisation avec Ansible](10-ansible/README.md)
- [Étapes 29 à 35 – API Node.js / Express](11-api-express/README.md)
- [Étapes 36 et 37 – Variables d'environnement](12-variables-env/README.md)
- [Étapes 38 à 42 – Dockerisation frontend + API](13-docker-fullstack/README.md)

### Activité 4 – Infrastructure, sécurité, base de données, tests et pipeline DevSecOps

- [Étapes 43 à 45 – Infrastructure automatisée (Vagrant + Ansible)](14-infra-automatisee/README.md)
- [Étapes 46 à 52 – Évolution et sécurisation de l'API](15-api-securite/README.md)
- [Étapes 53 à 56 – Base de données PostgreSQL et Prisma](16-postgresql-prisma/README.md)
- [Étapes 57 à 60 – Tests applicatifs](17-tests/README.md)
- [Étapes 61 à 69 – Pipeline DevSecOps Jenkins](18-pipeline-devsecops/README.md)

### Activité 5 – CI/CD GitHub, Git workflow, images, Harbor et supply chain

- [Étapes 70 à 78 – GitHub Actions et sécurité GitHub](19-github-actions/README.md)
- [Étapes 79 à 84 – Git workflow, Conventional Commits et releases](20-git-workflow/README.md)
- [Étapes 85 à 89 – Optimisation des images (multi-stage, buildx, multi-arch)](21-optimisation-images/README.md)
- [Étapes 90 à 95 – Registre privé Harbor](22-harbor/README.md)
- [Étapes 96 à 105 – Sécurité de la supply chain (SBOM, Cosign, SLSA)](23-supply-chain/README.md)

### Activité 6 – Cloud local, Terraform et automatisation

- [Étapes 106 à 117 – Cloud local avec Floci](24-floci/README.md)
- [Étapes 118 à 123 – Introduction à Terraform](25-terraform/README.md)
- [Étapes 124 à 133 – Terraform avancé (modules, state, IaC scan, OpenTofu, Terragrunt, Pulumi)](26-terraform-avance/README.md)
- [Étapes 134 et 135 – Automatisation Terraform + Ansible](27-terraform-ansible/README.md)

### Activité 7 – Kubernetes et sécurité Kubernetes

- [Étapes 136 à 143 – Introduction à Kubernetes (K3s)](28-kubernetes/README.md)
- [Étapes 144 à 146 – Kubernetes avec Ansible et Vagrant](29-kubernetes-ansible/README.md)
- [Étapes 147 à 152 – ConfigMap, Secret, PVC et Ingress](30-k8s-config/README.md)
- [Étapes 153 à 155 – HTTPS avec cert-manager](31-https/README.md)
- [Étapes 156 à 160 – Probes, ressources et HPA](32-sante/README.md)
- [Étapes 161 à 166 – RBAC, securityContext et Pod Security Standards](33-rbac/README.md)
- [Étapes 167 à 170 – NetworkPolicies, Cilium et Hubble](34-network/README.md)
- [Étapes 171 à 177 – Policy as Code : Kyverno et Gatekeeper](35-policy-as-code/README.md)
- [Étapes 178 à 184 – Vault, External Secrets et Sealed Secrets](36-secrets/README.md)
- [Étapes 185 à 189 – Trivy Operator, Kubescape et Falco](37-securite-continue/README.md)

### Activité 8 – Helm, Kustomize, GitOps et observabilité

- [Étapes 190 à 195 – Helm](38-helm/README.md)
- [Étapes 196 à 200 – Kustomize](39-kustomize/README.md)
- [Étapes 201 à 204 – Images Harbor et vérification des signatures (Kyverno)](40-registre-signature/README.md)
- [Étapes 205 à 210 – GitOps avec Argo CD](41-argocd/README.md)
- [Étapes 211 à 215 – Environnements GitOps, promotion et ApplicationSet](42-gitops-environnements/README.md)
- [Étapes 216 à 218 – Pipeline CI/CD GitOps (Jenkins → dépôt GitOps → Argo CD)](43-pipeline-gitops/README.md)
- [Étapes 219 à 225 – Monitoring applicatif : Prometheus et Grafana](44-monitoring/README.md)
- [Étapes 226 à 230 – OpenTelemetry et traces distribuées (Tempo)](45-opentelemetry/README.md)
- [Étapes 231 à 233 – Centralisation des logs (Loki) : métrique → log → trace](46-logs/README.md)
- [Étapes 234 à 237 – SLI, SLO, alerte Prometheus et runbook](47-slo-alerting/README.md)
- [Étapes 238 à 242 – DAST OWASP ZAP et tests de charge k6 dans le pipeline](48-dast-performance/README.md)

### Activité 9 – Livraison progressive, données, identité, service mesh et CI/CD sécurisée

- [Étapes 243 à 248 – Progressive Delivery : Argo Rollouts (Blue/Green, Canary, rollback Prometheus) et feature flag OpenFeature](49-progressive-delivery/README.md)
- [Étapes 249 à 252 – PostgreSQL avec l'opérateur CloudNativePG : bascule automatique, sauvegarde S3 (Floci) et restauration](50-cloudnativepg/README.md)
- [Étapes 253 à 255 – Velero : sauvegarde, suppression et restauration du namespace portfolio-dev](51-velero/README.md)
- [Étapes 256 à 259 – Keycloak : realm et client OIDC, connexion dans le portfolio, rôles user/developer/admin et routes API protégées](52-keycloak/README.md)
- [Étapes 260 à 263 – Service mesh Istio (comparé à Linkerd) : mTLS STRICT entre frontend et API, routage entre 2 versions](53-service-mesh/README.md)
- [Étapes 264 à 268 – CI/CD sécurisée : jeton OIDC éphémère au lieu d'un secret statique, runners GitHub Actions éphémères dans K3s (ARC) à moindre privilège](54-cicd-securisee/README.md)
- [Étapes 269 et 270 – GitLab CI/CD : pipeline reproduit (tests, Gitleaks, Semgrep, npm audit, build, Trivy, registre) sur un runner auto-hébergé, comparaison Jenkins / GitHub Actions / GitLab CI](55-gitlab-ci/README.md)
- [Étapes 271 à 273 – Flux CD : cluster de test k3d, Portfolio déployé par Flux (dérive, suspend/resume, changement par Git), comparaison Argo CD / Flux](56-flux-cd/README.md)
- [Étapes 274 à 277 – Multi-cluster : second cluster k3d, Portfolio sur 2 clusters avec Argo CD (Applications puis ApplicationSet) et avec Karmada (PropagationPolicy, OverridePolicy), comparaison ApplicationSet / Karmada](57-multi-cluster/README.md)

## Architecture finale

```
Navigateur ──► frontend (Next.js, :3000) ──► api (Express, :4000) ──► db (PostgreSQL 16)
     └───────── formulaire de contact ─────────►┘
                          réseau Docker Compose « portfolio-net »
```

Lancement de la stack complète :

```bash
cp .env.example .env     # puis choisir un mot de passe PostgreSQL
docker compose -f docker-compose.fullstack.yml up -d --build
```

Le mini CV de l'étape 5 a évolué en petite application de portfolio (HTML5, CSS3, JavaScript).

## Étape 5 – Mini CV One Page
Code de la première version, avant son évolution en portfolio : commit [7702fbd](https://github.com/Amal356/cv-devsecops/tree/7702fbd).

![Mini CV](screenshots/01-cv.png)

## Étape 7 – Évolution vers un DevSecOps Portfolio

Sections : **About, Skills, DevSecOps Skills, Projects, Experience, Contact**.

Principales améliorations :

- barre de navigation fixe avec liens d'ancrage vers chaque section et défilement doux ;
- page découpée en sections au lieu d'un CV en deux colonnes ;
- thème clair / sombre, mémorisé dans le navigateur, qui suit aussi la préférence du système ;
- mise en page adaptée aux petits écrans (responsive) ;
- contenu des projets séparé de la mise en page, dans le code JavaScript.

![Portfolio](screenshots/02-portfolio.png)

## Étape 8 – Section DevSecOps Skills

Technologies du projet : Git, Docker, Jenkins, Kubernetes, Ansible, Terraform, Argo CD.
Git, Docker et Jenkins sont marqués « Pratiqué dans ce projet », les autres « Au programme ».

![DevSecOps Skills](screenshots/03-devsecops-skills.png)

## Étape 9 – Projects générés dynamiquement en JavaScript

Les projets sont décrits dans un tableau d'objets, puis la page est construite par une fonction :

```javascript
const projets = [
  {
    titre: "Plateforme d'analyse des réservations",
    periode: "2025 · Desert Navigation",
    description: "Analyse des réservations Airbnb et Booking ...",
    technologies: ["Python", "PostgreSQL", "React", "Node.js", "JWT"]
  },
  // ...
];

function creerProjet(p) {
  const bloc = document.createElement("article");
  const titre = document.createElement("h3");
  titre.textContent = p.titre;
  // ... description, technologies, lien
  bloc.append(titre /* ... */);
  return bloc;
}

document.getElementById("project-list").append(...projets.map(creerProjet));
```

Ajouter un projet revient à ajouter un objet au tableau.

![Projects](screenshots/04-projects.png)

## Étape 10 – Dockerfile (Nginx)

Fichier `Dockerfile` à la racine du projet :

```dockerfile
# Image officielle Nginx, version légère (Alpine Linux)
FROM nginx:alpine

# Copie du site statique dans le dossier servi par Nginx
COPY index.html style.css script.js /usr/share/nginx/html/

# Nginx écoute sur le port 80 dans le conteneur
EXPOSE 80
```

Explication :

- `FROM nginx:alpine` : l'image de départ est Nginx sur Alpine Linux, une base très légère (quelques dizaines de Mo).
- `COPY ...` : les trois fichiers du portfolio sont copiés dans `/usr/share/nginx/html/`, le dossier que Nginx sert par défaut. Le portfolio est un site statique, il n'y a donc rien à compiler.
- `EXPOSE 80` : indique que le conteneur écoute sur le port 80. La publication vers la machine se fait ensuite avec `-p` ou Docker Compose.

Un fichier `.dockerignore` exclut du build ce qui n'est pas utile au site (`.git`, `screenshots`, `README.md`, `Dockerfile`, `docker-compose.yml`).

![Dockerfile](screenshots/05-dockerfile.png)

## Étape 11 – Construction de l'image `cv-docker`

```bash
docker build -t cv-docker .
docker images
```

`-t cv-docker` donne le nom `cv-docker` à l'image (tag `latest` par défaut) et `.` indique que le contexte de build est le dossier courant.

![Build de l'image](screenshots/06-docker-build.png)

## Étape 12 – Exécution du conteneur

```bash
docker run -d --name cv -p 8081:80 cv-docker
docker ps
```

- `-d` : le conteneur tourne en arrière-plan ;
- `--name cv` : nom du conteneur ;
- `-p 8081:80` : le port 8081 de la VM est relié au port 80 de Nginx dans le conteneur.

Résultat de `docker ps` :

```
CONTAINER ID   IMAGE       COMMAND                  CREATED         STATUS         PORTS                                         NAMES
ae8f56711996   cv-docker   "/docker-entrypoint.…"   7 seconds ago   Up 6 seconds   0.0.0.0:8081->80/tcp, [::]:8081->80/tcp       cv
```

![docker run et docker ps](screenshots/07-docker-run.png)

Accès depuis la machine physique : `http://localhost:8081` (redirection de port VirtualBox 8081 → 8081 de la VM).

![Portfolio servi par Nginx](screenshots/08-portfolio-docker.png)

Preuve que c'est bien Nginx qui répond (version et journaux d'accès du conteneur) :

```bash
docker exec cv nginx -v
docker logs --tail 5 cv
```

![Version de Nginx et journaux d'accès](screenshots/08b-nginx-logs.png)

En-tête de réponse HTTP vu dans les outils du navigateur (`Server: nginx/1.31.6`) :

![En-tête Server: nginx](screenshots/08d-nginx-header.png)

## Étape 13 – Déploiement avec Docker Compose

Fichier `docker-compose.yml` :

```yaml
services:
  cv:
    build: .
    image: cv-docker
    container_name: cv-compose
    ports:
      - "8081:80"
    restart: unless-stopped
```

Le conteneur de l'étape 12 est d'abord supprimé pour libérer le port 8081, puis le service est lancé :

```bash
docker rm -f cv
docker compose up -d
docker compose ps
```

`restart: unless-stopped` relance le conteneur après un redémarrage de la VM.

Résultat de `docker compose ps` :

```
NAME         IMAGE       COMMAND                  SERVICE   CREATED          STATUS          PORTS
cv-compose   cv-docker   "/docker-entrypoint.…"   cv        20 minutes ago   Up 20 minutes   0.0.0.0:8081->80/tcp, [::]:8081->80/tcp
```

![docker compose up et ps](screenshots/09-docker-compose.png)

![Portfolio déployé avec Compose](screenshots/10-portfolio-compose.png)

## Étape 14 – Publication sur GitHub via SSH

Dépôt GitHub mis à jour : https://github.com/Amal356/cv-devsecops

Commandes Git utilisées dans la VM :

```bash
cd ~/cv-devsecops
git status
git add .
git commit -m "Dockerisation : Dockerfile, docker-compose et documentation"
git push
git log --oneline
```

Le dépôt distant utilise SSH (`git@github.com:Amal356/cv-devsecops.git`), configuré à l'étape 6 : aucun mot de passe n'est demandé au push.

![git push](screenshots/11-git-push-final.png)

Contenu du dépôt sur GitHub après le push :

![Dépôt GitHub](screenshots/12-depot-github.png)

---

## Partie IV – Vagrant (étapes 15 à 17)

Toute la partie Vagrant (installation, Vagrantfile, vagrant ssh, configuration automatique) est documentée ici : [07-vagrant/README.md](07-vagrant/README.md)

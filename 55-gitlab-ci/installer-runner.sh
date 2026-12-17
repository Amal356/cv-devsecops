#!/usr/bin/env bash
# Activité 10, partie 53 : GitLab Runner auto-hébergé sur la VM (executor docker).
# Le jeton glrt-… est saisi au clavier (invisible), utilisé une fois, puis oublié : jamais dans Git ni à l'écran.
set -euo pipefail
if ! command -v gitlab-runner >/dev/null; then
  sudo curl -fL --retry 5 -o /usr/local/bin/gitlab-runner \
    https://gitlab-runner-downloads.s3.amazonaws.com/latest/binaries/gitlab-runner-linux-amd64
  sudo chmod +x /usr/local/bin/gitlab-runner
  id gitlab-runner >/dev/null 2>&1 || sudo useradd --comment 'GitLab Runner' --create-home gitlab-runner --shell /bin/bash
  sudo gitlab-runner install --user=gitlab-runner --working-directory=/home/gitlab-runner
  sudo gitlab-runner start
fi
gitlab-runner --version | head -1
read -rsp "Colle le jeton du runner (glrt-…) puis Entrée : " TOKEN; echo
sudo gitlab-runner register --non-interactive \
  --url https://gitlab.com --token "$TOKEN" \
  --executor docker --docker-image node:22-alpine \
  --docker-pull-policy if-not-present \
  --docker-volumes /var/run/docker.sock:/var/run/docker.sock \
  --description lab-runner-cv-devsecops
unset TOKEN
sudo gitlab-runner verify
sudo gitlab-runner status

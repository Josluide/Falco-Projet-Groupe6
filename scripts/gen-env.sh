#!/usr/bin/env bash
# Génère un .env avec des mots de passe aléatoires (ne jamais versionner .env)
set -euo pipefail
cd "$(dirname "$0")/.."
[ -f .env ] && { echo ".env existe déjà, rien fait."; exit 0; }
rnd() { openssl rand -base64 24 | tr -dc 'A-Za-z0-9' | head -c 20; }
sed -e "s/^GRAFANA_ADMIN_PASSWORD=.*/GRAFANA_ADMIN_PASSWORD=$(rnd)/" \
    -e "s/^UI_PASSWORD=.*/UI_PASSWORD=$(rnd)/" \
    -e "s/^MAILPIT_PASSWORD=.*/MAILPIT_PASSWORD=$(rnd)/" \
    -e "s/^POSTGRES_PASSWORD=.*/POSTGRES_PASSWORD=$(rnd)/" \
    .env.example > .env
chmod 600 .env
echo ".env généré (identifiants dans le fichier)."

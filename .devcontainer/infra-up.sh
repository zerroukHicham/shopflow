#!/usr/bin/env bash
# Démarre l'infrastructure (PostgreSQL, Kafka, Kafka UI, Keycloak, Zipkin).
# Appelé automatiquement à chaque démarrage du codespace ; peut être relancé à la main.
cd "$(dirname "$0")/.."
bash .devcontainer/docker-pret.sh
if ! docker info >/dev/null 2>&1; then
  echo "Docker n'est pas encore prêt : relancez  bash .devcontainer/infra-up.sh  dans un instant."; exit 0
fi
docker compose up -d
echo
echo "Infrastructure lancée. État détaillé :  ./scripts/verifier-poste.sh"

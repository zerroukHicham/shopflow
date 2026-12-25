#!/usr/bin/env bash
# Exécuté une seule fois à la création du codespace (≈ 3 min).
cd "$(dirname "$0")/.."
bash .devcontainer/docker-pret.sh
echo "==> Téléchargement des images Docker de l'infrastructure"
docker compose pull -q || true
docker pull -q postgres:17 >/dev/null 2>&1 || true            # image utilisée par Testcontainers (TP7)
echo "==> Mise en cache des dépendances Maven de toute la formation"
mvn -B -q -f .devcontainer/warmup-pom.xml dependency:go-offline || true
echo "==> Poste prêt"

#!/usr/bin/env bash
# =====================================================================
#  Rattraper le groupe : remplace votre code par la solution d'un TP.
#
#  ./scripts/rattraper.sh 4     -> votre projet devient la solution du TP4
#                                  (= point de départ du TP5)
#
#  Vos modifications en cours sont d'abord sauvegardées dans un commit
#  « sauvegarde avant rattrapage », vous ne perdez rien.
# =====================================================================
set -euo pipefail
cd "$(dirname "$0")/.."

N="${1:?Usage : $0 <numéro du TP dont vous voulez la solution, 1-12>}"
TAG=$(printf "tp%02d-solution" "$N")
# Dépôt de référence du formateur (contient un tag par solution de TP)
REFERENCE="${SHOPFLOW_REFERENCE:-https://github.com/formation-microservices/shopflow-formation.git}"

git remote get-url solution >/dev/null 2>&1 || git remote add solution "$REFERENCE"
git fetch --quiet solution "refs/tags/$TAG:refs/tags/$TAG"

git add -A
git commit --quiet -m "Sauvegarde avant rattrapage ($TAG)" || true

# Le contenu du projet (index + fichiers) devient exactement celui de la solution
git read-tree --reset -u "$TAG"
git commit --quiet -m "Rattrapage : solution du TP$N" || true

echo "✔ Votre projet contient maintenant la solution du TP$N ($TAG)."
echo "  Recompilez avec : mvn clean install -DskipTests"

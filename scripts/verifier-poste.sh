#!/usr/bin/env bash
# =====================================================================
#  Vérifie que le poste (codespace ou machine locale) est prêt pour les TPs.
#  ./scripts/verifier-poste.sh          -> vérification
#  ./scripts/verifier-poste.sh --up     -> démarre l'infrastructure puis vérifie (attend Keycloak)
# =====================================================================
set -u
export MSYS_NO_PATHCONV=1   # Git Bash (Windows) : ne pas réécrire /opt/... en chemin Windows
cd "$(dirname "$0")/.."
KO=0
ok()  { echo "  ✓ $1"; }
ko()  { echo "  ✗ $1"; KO=1; }

if [ "${1:-}" = "--up" ]; then bash .devcontainer/docker-pret.sh; docker compose up -d >/dev/null 2>&1; fi

echo "Outils"
java -version 2>&1 | grep -qE 'version "21' && ok "Java 21" || ko "Java 21 introuvable (java -version)"
command -v mvn >/dev/null && ok "Maven $(mvn -v 2>/dev/null | head -1 | awk '{print $3}')" || ko "Maven introuvable"
if docker info >/dev/null 2>&1; then ok "Docker opérationnel"; DOCKER=1; else
  ko "Docker ne répond pas"; DOCKER=0
  [ -f /tmp/dockerd.log ] && { echo "    --- fin du journal du démon Docker (/tmp/dockerd.log) ---"; tail -25 /tmp/dockerd.log | sed 's/^/    /'; }
fi
docker compose version >/dev/null 2>&1 && ok "Docker Compose" || ko "Docker Compose introuvable"

echo "Ressources"
if command -v free >/dev/null; then
  MEM=$(free -g | awk '/Mem:/{print $2}'); CPU=$(nproc)
  [ "$MEM" -ge 14 ] && ok "Mémoire : ${MEM} Go" || ko "Mémoire : ${MEM} Go (16 Go conseillés : machine 4 cœurs)"
  [ "$CPU" -ge 4 ] && ok "Processeurs : ${CPU}" || ko "Processeurs : ${CPU} (4 conseillés)"
fi

echo "Infrastructure (docker compose)"
wait_http() {  # wait_http <url> <secondes>
  for _ in $(seq 1 "$2"); do curl -fsS -o /dev/null "$1" 2>/dev/null && return 0; sleep 1; done; return 1
}
W=5; [ "${1:-}" = "--up" ] && W=120; [ "$DOCKER" = 0 ] && W=1
docker exec shopflow-postgres pg_isready -U shopflow >/dev/null 2>&1 && ok "PostgreSQL (5432)" || ko "PostgreSQL ne répond pas"
docker exec shopflow-postgres psql -U shopflow -lqt 2>/dev/null | grep -q catalog_db && ok "Bases catalog_db / order_db / inventory_db" || ko "Bases de données absentes"
docker exec shopflow-kafka /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --list >/dev/null 2>&1 && ok "Kafka (9092)" || ko "Kafka ne répond pas"
wait_http http://localhost:8180/realms/shopflow/.well-known/openid-configuration $W && ok "Keycloak, realm shopflow (8180)" || ko "Keycloak pas prêt (il met ~1 min à démarrer : relancer avec --up)"
wait_http http://localhost:9411/health $W && ok "Zipkin (9411)" || ko "Zipkin ne répond pas"
wait_http http://localhost:8090 $W && ok "Kafka UI (8090)" || ko "Kafka UI ne répond pas"

echo
if [ $KO -eq 0 ]; then echo "Poste prêt ✅"; else echo "Poste incomplet ❌  (voir les lignes ✗ ; en cas de doute : docker compose up -d puis relancer)"; fi
exit $KO

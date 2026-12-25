#!/usr/bin/env bash
# Compile puis démarre en arrière-plan tous les services présents, dans le bon ordre.
# Journaux : logs/<service>.log     Arrêt : ./scripts/arreter-tout.sh
set -u
cd "$(dirname "$0")/.."
mkdir -p logs
echo "==> Compilation (mvn install -DskipTests)"
mvn -B -q install -DskipTests || { echo "La compilation échoue : corrigez avant de lancer."; exit 1; }
ORDER="discovery-server catalog-service inventory-service order-service notification-service api-gateway"
for SVC in $ORDER; do
  [ -d "$SVC" ] || continue
  if [ -f "logs/$SVC.pid" ] && kill -0 "$(cat logs/$SVC.pid)" 2>/dev/null; then echo "  = $SVC tourne déjà"; continue; fi
  ./scripts/lancer.sh "$SVC" > "logs/$SVC.log" 2>&1 &
  echo $! > "logs/$SVC.pid"
  printf "  … %-22s" "$SVC"
  for _ in $(seq 1 90); do
    grep -q "Started .* in" "logs/$SVC.log" 2>/dev/null && { echo "démarré"; break; }
    kill -0 "$(cat logs/$SVC.pid)" 2>/dev/null || { echo "ÉCHEC (voir logs/$SVC.log)"; break; }
    sleep 2
  done
done
echo "Terminé. Suivre un journal :  tail -f logs/order-service.log"

#!/usr/bin/env bash
# Arrête les services lancés par demarrer-tout.sh (l'infrastructure Docker reste en marche).
cd "$(dirname "$0")/.."
for f in logs/*.pid; do
  [ -f "$f" ] || continue
  PID=$(cat "$f"); pkill -P "$PID" 2>/dev/null; kill "$PID" 2>/dev/null
  echo "  arrêté : $(basename "$f" .pid)"; rm -f "$f"
done

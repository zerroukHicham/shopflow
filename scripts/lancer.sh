#!/usr/bin/env bash
# Lance UN service avec une mémoire limitée (indispensable en codespace).
#   ./scripts/lancer.sh catalog-service
# Pensez à compiler une fois avant :  mvn -q install -DskipTests
set -eu
cd "$(dirname "$0")/.."
SVC="${1:?Usage : ./scripts/lancer.sh <module>   ex. catalog-service}"
[ -d "$SVC" ] || { echo "Module $SVC introuvable"; exit 1; }
exec mvn -q -pl "$SVC" spring-boot:run \
  -Dspring-boot.run.jvmArguments="-Xmx320m -XX:+UseSerialGC -XX:TieredStopAtLevel=1 -Xss512k"

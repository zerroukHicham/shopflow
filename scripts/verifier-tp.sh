#!/usr/bin/env bash
# =====================================================================
#  Vérification automatique des TPs ShopFlow
#
#  ./scripts/verifier-tp.sh build   -> compile tout le projet et lance les tests (mvn verify)
#  ./scripts/verifier-tp.sh 5       -> vérifie que le TP5 est réalisé
#  ./scripts/verifier-tp.sh all     -> tableau récapitulatif de tous les TPs
#
#  Code de sortie : 0 = TP validé, 1 = TP incomplet.
#  Utilisé par GitHub Actions (et GitHub Classroom) à chaque push.
# =====================================================================
set -u
cd "$(dirname "$0")/.."

OK=0
fail() { echo "  ✗ $1"; OK=1; }
pass() { echo "  ✓ $1"; }

# has <fichier|dossier> <regex> <message> : le texte doit apparaître dans un fichier
has() {
  local where="$1" pattern="$2" msg="$3"
  if [ -e "$where" ] && grep -rqsE --include='*.java' --include='*.xml' --include='*.yml' --include='*.yaml' -- "$pattern" "$where"; then
    pass "$msg"
  else
    fail "$msg"
  fi
}
exists() { if [ -e "$1" ]; then pass "$2"; else fail "$2"; fi; }

tp1() {
  echo "TP1 - Projet Maven multi-module"
  has pom.xml '<packaging>pom</packaging>' "POM parent de type pom"
  has pom.xml 'spring-boot-starter-parent' "Héritage de spring-boot-starter-parent"
  has pom.xml 'spring-cloud-dependencies' "BOM Spring Cloud importé"
  has pom.xml '<module>catalog-service</module>' "Module catalog-service déclaré"
  has pom.xml '<module>order-service</module>' "Module order-service déclaré"
  has catalog-service/src/main/java '@SpringBootApplication' "Classe principale de catalog-service"
  has order-service/src/main/java '@SpringBootApplication' "Classe principale d'order-service"
  has catalog-service/src/main/resources 'port: *8081' "catalog-service sur le port 8081"
  has order-service/src/main/resources 'port: *8082' "order-service sur le port 8082"
}

tp2() {
  echo "TP2 - API REST, JPA, validation, ProblemDetail"
  has catalog-service/src/main/java '@Entity' "Entité JPA Product"
  has catalog-service/src/main/java 'findBySku' "ProductRepository.findBySku"
  has catalog-service/src/main/java '@GetMapping\("/\{sku\}"\)' "GET /api/products/{sku}"
  has catalog-service/src/main/java '@PostMapping' "POST /api/products"
  has catalog-service/src/main/java '@Valid' "Validation des entrées (@Valid)"
  has catalog-service/src/main/java 'ProblemDetail' "Erreurs au format ProblemDetail"
  has catalog-service/src/main/resources 'problemdetails' "spring.mvc.problemdetails activé"
  has order-service/src/main/java '@RequestMapping\("/api/orders"\)' "OrderController /api/orders"
}

tp3() {
  echo "TP3 - Appel synchrone order -> catalog"
  has order-service/pom.xml 'spring-boot-starter-restclient' "Starter restclient"
  has order-service/src/main/java '@HttpExchange' "Interface déclarative @HttpExchange"
  has order-service/src/main/java 'setReadTimeout' "Read timeout configuré"
  has order-service/src/main/java 'setConnectTimeout' "Connect timeout configuré"
  has order-service/src/main/java 'ProductUnavailableException' "Erreur métier produit indisponible"
  has order-service/src/main/resources 'base-url' "URL du catalogue externalisée"
}

tp4() {
  echo "TP4 - Eureka et API Gateway"
  has discovery-server/src/main/java '@EnableEurekaServer' "discovery-server (@EnableEurekaServer)"
  has api-gateway/pom.xml 'spring-cloud-starter-gateway-server-webflux' "Gateway Spring Cloud (WebFlux)"
  has api-gateway/src/main/resources 'lb://catalog-service' "Route vers lb://catalog-service"
  has api-gateway/src/main/resources 'lb://order-service' "Route vers lb://order-service"
  has order-service/src/main/java '@LoadBalanced' "RestClient.Builder @LoadBalanced"
  has catalog-service/pom.xml 'eureka-client' "catalog-service enregistré dans Eureka"
}

tp5() {
  echo "TP5 - Circuit breaker"
  has order-service/pom.xml 'circuitbreaker-resilience4j' "Dépendance Resilience4j"
  has order-service/src/main/java 'Resilience4JCircuitBreakerFactory' "Configuration du circuit breaker"
  has order-service/src/main/java 'ignoreExceptions' "Erreurs métier ignorées par le circuit"
  has order-service/src/main/java 'circuitBreaker.run\(' "Appel protégé par le circuit breaker"
  has order-service/src/main/java 'SERVICE_UNAVAILABLE' "Réponse 503 en cas de panne"
}

tp6() {
  echo "TP6 - Observabilité"
  has catalog-service/pom.xml 'spring-boot-starter-zipkin' "Tracing Zipkin dans catalog-service"
  has order-service/pom.xml 'spring-boot-starter-zipkin' "Tracing Zipkin dans order-service"
  has api-gateway/pom.xml 'spring-boot-starter-actuator' "Actuator dans la gateway"
  has order-service/src/main/resources 'probability' "Échantillonnage des traces configuré"
  has catalog-service/src/main/resources 'probes' "Probes liveness / readiness"
}

tp7() {
  echo "TP7 - Tests"
  has catalog-service/src/test/java '@WebMvcTest' "Test de tranche @WebMvcTest"
  has catalog-service/src/test/java '@MockitoBean' "Dépendance simulée (@MockitoBean)"
  has catalog-service/src/test/java '@ServiceConnection' "Test d'intégration Testcontainers"
  has catalog-service/pom.xml 'testcontainers-postgresql' "Module Testcontainers PostgreSQL"
}

tp8() {
  echo "TP8 - Kafka : publication et consommation"
  has pom.xml '<module>shopflow-events</module>' "Module shopflow-events"
  exists shopflow-events/src/main/java/com/shopflow/events/OrderCreatedEvent.java "Événement OrderCreatedEvent"
  has order-service/src/main/java 'KafkaTemplate' "order-service publie dans Kafka"
  has inventory-service/src/main/java '@KafkaListener' "inventory-service consomme"
  has notification-service/src/main/java '@KafkaListener' "notification-service consomme"
  has notification-service/src/main/resources 'group-id: *notification-service' "Consumer group distinct pour la notification"
}

tp9() {
  echo "TP9 - Retry, DLT, idempotence"
  has inventory-service/src/main/java '@RetryableTopic' "Retries non bloquants (@RetryableTopic)"
  has inventory-service/src/main/java '@DltHandler' "Gestion de la Dead Letter Topic"
  has inventory-service/src/main/java 'processedEvents?\.existsById|existsById\(event\.eventId' "Consommateur idempotent"
  has inventory-service/src/main/resources 'ErrorHandlingDeserializer' "ErrorHandlingDeserializer configuré"
}

tp10() {
  echo "TP10 - Saga et Transactional Outbox"
  has order-service/src/main/java 'class OutboxEvent' "Entité OutboxEvent"
  has order-service/src/main/java 'Propagation.MANDATORY' "Écriture outbox dans la transaction métier"
  has order-service/src/main/java '@Scheduled' "Publieur périodique de l'outbox"
  has order-service/src/main/java 'Topics.STOCK_REJECTED' "order-service écoute la réponse du stock"
  has order-service/src/main/java 'reject\(\)' "Compensation : commande REJECTED"
}

tp11() {
  echo "TP11 - Resource servers"
  has catalog-service/pom.xml 'security-oauth2-resource-server' "catalog-service resource server"
  has order-service/pom.xml 'security-oauth2-resource-server' "order-service resource server"
  has catalog-service/src/main/java 'realm_access' "Conversion des rôles Keycloak"
  has catalog-service/src/main/java 'hasRole\("ADMIN"\)' "Création de produit réservée à ADMIN"
  has catalog-service/src/main/resources 'issuer-uri' "issuer-uri Keycloak configuré"
  has catalog-service/src/test/java 'jwt\(\)' "Tests de sécurité avec jwt()"
}

tp12() {
  echo "TP12 - Sécurité de bout en bout"
  has api-gateway/src/main/java 'oauth2Login' "Login OIDC dans la gateway"
  has api-gateway/src/main/resources 'TokenRelay' "Filtre TokenRelay"
  has order-service/src/main/resources 'client_credentials' "Enregistrement client_credentials"
  has order-service/src/main/java 'OAuth2ClientHttpRequestInterceptor' "Token ajouté aux appels vers le catalogue"
}

build() {
  echo "Build Maven complet + tests"
  if [ ! -f pom.xml ]; then pass "pas encore de pom.xml (normal avant le TP1)"; return; fi
  if command -v mvn >/dev/null; then MVN=mvn; else MVN=./mvnw; fi
  $MVN -B -ntp verify && pass "mvn verify" || fail "mvn verify (voir les logs ci-dessus)"
}

case "${1:-all}" in
  build) build ;;
  all)
    printf "| TP | Statut |\n|---|---|\n"
    for n in 1 2 3 4 5 6 7 8 9 10 11 12; do
      OK=0; "tp$n" >/dev/null; [ $OK -eq 0 ] && s="✅" || s="❌"
      printf "| TP%s | %s |\n" "$n" "$s"
    done
    exit 0 ;;
  [0-9]|1[0-2]) "tp$1" ;;
  *) echo "Usage : $0 build | all | <numéro de TP 1-12>"; exit 2 ;;
esac
exit $OK

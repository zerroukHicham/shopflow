# ShopFlow — projet fil rouge de la formation microservices

Boutique en ligne simplifiée, découpée en microservices **Spring Boot 4.2 / Java 21 / Spring Cloud 2026.0**, avec **Kafka**, **Keycloak** et **Maven** multi-module.

> **Participants : par où commencer ?**
> 1. Ouvrez votre dépôt personnel (lien reçu via GitHub Classroom).
> 2. Bouton vert **Code** → onglet **Codespaces** → **Create codespace on main** (≈ 3 min la première fois).
> 3. Au démarrage, l'infrastructure se lance toute seule (aussi après une pause). Vérifier : `./scripts/verifier-poste.sh` → « Poste prêt ✅ ».
> 4. Lancer un service (mémoire limitée) : `./scripts/lancer.sh catalog-service` · tout lancer d'un coup : `./scripts/demarrer-tout.sh` · tout arrêter : `./scripts/arreter-tout.sh`.
> 5. Énoncés des TPs : dossier [`tps/`](tps/README.md). Vérifier un TP : `./scripts/verifier-tp.sh <n>`. Rendre : `git add -A && git commit -m "TP<n>" && git push`.

```
                    ┌──────────────┐        ┌────────────────┐
  navigateur/curl ─▶│ api-gateway  │──lb──▶ │ catalog-service│──▶ catalog_db
                    │   :8080      │        │     :8081      │
                    └──────┬───────┘        └───────▲────────┘
                           │ lb                     │ REST (client_credentials)
                           ▼                        │
                    ┌──────────────┐  outbox  ┌─────┴────────┐
                    │ order-service│ ───────▶ │    KAFKA     │ ◀── inventory-service :8083 ──▶ inventory_db
                    │    :8082     │ ◀─────── │    :9092     │ ──▶ notification-service
                    └──────┬───────┘  saga    └──────────────┘
                           ▼
                        order_db           Eureka :8761 · Keycloak :8180 · Zipkin :9411 · Kafka UI :8090
```

## Démarrage rapide

```bash
# 1. Infrastructure (Postgres, Kafka, Kafka UI, Keycloak, Zipkin)
docker compose up -d

# 2. Compiler tout le projet
mvn clean install -DskipTests

# 3. Lancer les services (un terminal par service, ou via IntelliJ), DANS CET ORDRE :
mvn -pl discovery-server spring-boot:run
mvn -pl catalog-service spring-boot:run
mvn -pl inventory-service spring-boot:run
mvn -pl order-service spring-boot:run
mvn -pl notification-service spring-boot:run
mvn -pl api-gateway spring-boot:run
```

Puis ouvrir `requests.http` dans IntelliJ (ou VS Code + extension REST Client) et exécuter les requêtes.

| Composant | URL | Identifiants |
|---|---|---|
| API Gateway | http://localhost:8080 | alice / alice (USER), admin / admin (USER + ADMIN) |
| Eureka | http://localhost:8761 | — |
| Kafka UI | http://localhost:8090 | — |
| Keycloak (console admin) | http://localhost:8180 | admin / admin |
| Zipkin | http://localhost:9411 | — |

## Travailler sans rien installer : GitHub Codespaces

Bouton **Code → Codespaces → Create codespace on main** : un environnement Java 21 + Maven + Docker
démarre dans le navigateur (machine 4 cœurs / 16 Go conseillée). Ensuite, dans le terminal :

```bash
docker compose up -d
mvn clean install -DskipTests
```

Les ports (8080, 8090, 8180…) sont ouverts automatiquement dans l'onglet **Ports**.
Pensez à **arrêter le codespace** le soir (menu Codespaces → Stop) pour ne pas consommer votre quota.

## Une solution par TP (tags Git)

| Tag | Contenu |
|---|---|
| `debut-formation` | Uniquement l'infrastructure Docker. Point de départ du TP1. |
| `tp01-solution` | Projet Maven multi-module (parent + catalog-service + order-service) |
| `tp02-solution` | API REST, JPA, validation, ProblemDetail |
| `tp03-solution` | Appel synchrone order → catalog (@HttpExchange + timeouts) |
| `tp04-solution` | Eureka (discovery-server) + API Gateway |
| `tp05-solution` | Circuit breaker Resilience4j + simulation de panne |
| `tp06-solution` | Actuator, probes, traces Zipkin |
| `tp07-solution` | Tests de tranche + Testcontainers |
| `tp08-solution` | Kafka : OrderCreated, inventory-service et notification-service |
| `tp09-solution` | Retries non bloquants, DLT, consommateur idempotent |
| `tp10-solution` | Saga + Transactional Outbox |
| `tp11-solution` | Resource servers Keycloak |
| `tp12-solution` | Gateway OIDC + TokenRelay, client_credentials |

La solution du TP *n* est le point de départ du TP *n+1*.

**Rattraper le groupe** (par exemple pour démarrer le TP5 avec la solution du TP4) :

```bash
./scripts/rattraper.sh 4
mvn clean install -DskipTests
```

Votre travail en cours est d'abord sauvegardé dans un commit : rien n'est perdu.

## Vérifier son travail

```bash
./scripts/verifier-tp.sh 3      # le TP3 est-il complet ?
./scripts/verifier-tp.sh all    # tableau d'avancement des 12 TPs
./scripts/verifier-tp.sh build  # compilation + tests (mvn verify)
```

À chaque `git push`, GitHub Actions lance automatiquement ces vérifications :
le résultat est visible dans l'onglet **Actions** de votre dépôt.

## Scénarios de démonstration

- **Panne du catalogue (TP5)** : relancer catalog-service avec `--shopflow.chaos.delay-ms=4000` ou `--shopflow.chaos.failure-rate=0.6`, enchaîner des commandes, observer `http://localhost:8082/actuator/circuitbreakers`.
- **Saga (TP10)** : commander `CASQUE-BT` → CONFIRMED ; `CLAVIER-MECA` (stock 0) → REJECTED.
- **DLT (TP9)** : commander une quantité de `99` → 3 tentatives puis topic `shopflow.order.created-dlt` (visible dans Kafka UI).
- **Fan-out (TP8)** : notification-service reçoit les mêmes événements qu'inventory-service (autre consumer group).

## Prérequis

JDK 21, Maven 3.9+, Docker (Compose v2), Git, IntelliJ IDEA (ou VS Code), 16 Go de RAM conseillés.
Sans installation : GitHub Codespaces (voir plus haut).

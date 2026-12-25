# Énoncés des TPs


## Mémo du poste (Codespaces)

| Besoin | Commande |
|---|---|
| Vérifier que le poste est prêt | `./scripts/verifier-poste.sh` (ou `--up` pour relancer l'infrastructure) |
| Compiler tout le projet | `mvn -q install -DskipTests` |
| Lancer un service | `./scripts/lancer.sh catalog-service` (mémoire limitée) |
| Tout lancer / tout arrêter | `./scripts/demarrer-tout.sh` / `./scripts/arreter-tout.sh` |
| Ouvrir une interface web (Eureka, Zipkin, Kafka UI) | onglet **PORTS** → ligne du port → icône globe |
| Vérifier un TP | `./scripts/verifier-tp.sh <n>` |
| Rendre un TP | `git add -A && git commit -m "TP<n>" && git push` |
| En retard : repartir de la solution du TP n | `./scripts/rattraper.sh <n>` |

## Les 12 TPs

| TP | Jour | Sujet | Durée | Départ |
|---|---|---|---|---|
| [TP1](TP01.md) | Jour 1 | Projet Maven multi-module | 45 min | `debut-formation` |
| [TP2](TP02.md) | Jour 1 | API REST, JPA, validation, ProblemDetail | 50 min | `tp01-solution` |
| [TP3](TP03.md) | Jour 1 | Appel synchrone order → catalog | 40 min | `tp02-solution` |
| [TP4](TP04.md) | Jour 2 | Eureka et API Gateway | 50 min | `tp03-solution` |
| [TP5](TP05.md) | Jour 2 | Circuit breaker | 60 min | `tp04-solution` |
| [TP6](TP06.md) | Jour 2 | Observabilité | 45 min | `tp05-solution` |
| [TP7](TP07.md) | Jour 2 | Tests | 45 min | `tp06-solution` |
| [TP8](TP08.md) | Jour 3 | Kafka : publier et consommer | 75 min | `tp07-solution` |
| [TP9](TP09.md) | Jour 3 | Retry, DLT et idempotence | 60 min | `tp08-solution` |
| [TP10](TP10.md) | Jour 3 | Saga et Transactional Outbox | 60 min | `tp09-solution` |
| [TP11](TP11.md) | Jour 4 | Resource servers Keycloak | 75 min | `tp10-solution` |
| [TP12](TP12.md) | Jour 4 | Sécurité de bout en bout | 75 min | `tp11-solution` |

La solution du TP *n* est le tag `tpNN-solution` du dépôt de référence : c'est le point de départ du TP *n+1*.

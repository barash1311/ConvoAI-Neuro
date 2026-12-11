# Microservice Architecture

## Current topology

```mermaid
flowchart LR
    Client[Local API client] -->|identity and health only| Gateway[API Gateway :8080]
    Client -->|internal identity and health| Conversation[Conversation Service :8081]
    Client -->|internal identity and health| Intelligence[Intelligence Service :8082]
    Gateway -. no routes in Phase 01 .-> Conversation
    Gateway -. no routes in Phase 01 .-> Intelligence
    Contracts[common-contracts library] --> Gateway
    Contracts --> Conversation
    Contracts --> Intelligence
```

The dotted connections are intentionally absent behaviour: routing and explicit inter-service contracts begin in Phase 03.

## Deployment independence

Each service has its own Maven module, namespace, executable JAR, configuration set, port, security filter chain, tests, and entry point. No service depends on another service's implementation. The root POM provides aggregation and build governance only.

Independent deployability does not require separate physical machines. For cost and resource efficiency, all Phase 01 services can run on one developer or pilot host. Deployment separation can follow measured operational needs.

## Internal code boundaries

Future business-oriented services will use pragmatic ports and adapters: `domain`, `application`, `api`, `infrastructure`, and `configuration`. Phase 01 creates only packages containing real code; empty repositories, domain engines, and future-feature placeholders are intentionally absent.

## Communication strategy

Phase 03 will define explicit HTTP contracts and gateway routes. There are currently no proxy routes, service discovery system, wildcard forwarding, or internal REST clients. The gateway remains healthy when downstream services are absent.

## Data ownership

Future stateful services will own credentials, entities, repositories, migrations, transactions, and logical data stores. A physical database server may be shared for economy, but cross-service joins and a shared entity layer are prohibited. Changing a JDBC URL will not migrate data or guarantee schema compatibility.

## Resource posture

The services use only servlet web, security, validation, Actuator, and (for the gateway) Gateway Server Web MVC. There is no message broker, cache cluster, service registry, container orchestrator, monitoring stack, database driver, or AI dependency in this phase.

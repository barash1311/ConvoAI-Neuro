# ConvoAI-Neuro Backend

ConvoAI-Neuro is a research-oriented platform for knowledge-grounded, adaptive conversations supporting clinician-assisted ASD and ADHD screening research. It is not a clinically validated autonomous diagnostic system and must not be represented or used as one.

Backend version: `0.1.0-SNAPSHOT`  
Release target: `0.1.0`  
Current scope: V0.1 Phase 01 — Project Initialization & Microservice Architecture

## Architecture

This repository is a Maven multi-module monorepo containing three independently runnable Spring Boot services and one small technical-contract library:

- `api-gateway` — external entry point foundation; no routes exist in Phase 01.
- `conversation-service` — future interview-session orchestration boundary.
- `intelligence-service` — future model-independent AI integration boundary.
- `common-contracts` — immutable technical DTOs and genuinely shared API constants only.

Services do not depend on one another's implementation modules. They start without a database, Ollama, an AI model, or downstream services. See [the architecture overview](docs/architecture/MICROSERVICE_ARCHITECTURE.md).

## Technology baseline

| Component | Pinned version |
|---|---:|
| Java release target | 21 |
| Spring Boot | 4.0.10 |
| Spring Cloud | 2025.1.5 |
| Spring Framework | 7.0.11, managed by the Boot BOM |
| Spring Cloud Gateway | 5.0.5, managed by the Cloud BOM |
| Spring Security | 7.0.9, managed by the Boot BOM |
| Jackson Databind | 3.1.8, managed by the Boot BOM |
| Jakarta Validation API / Hibernate Validator | 3.1.1 / 9.0.3.Final |
| SLF4J / Logback | 2.0.20 / 1.5.38 |
| JUnit Jupiter / Mockito | 6.0.3 / 5.20.0 |
| Spring AI BOM | 2.0.3 (alignment only; no AI dependency is active) |
| Maven Wrapper distribution | 3.10.2 |
| Maven Wrapper tooling | 3.3.4 |
| Maven Clean Plugin | 3.5.0 |
| Maven Compiler Plugin | 3.14.1 |
| Maven Enforcer Plugin | 3.6.2 |
| Maven JAR Plugin | 3.5.1 |
| Maven Resources Plugin | 3.5.0 |
| Maven Surefire Plugin | 3.5.4 |

The build emits Java 21 bytecode and accepts JDK 21 through 27. Java 21 LTS is the supported project baseline. Version rationale and primary references are in [ADR-004](docs/decisions/ADR-004-DEPENDENCY-VERSIONS.md).

## Prerequisites

- JDK 21 LTS recommended (a JDK in the enforced 21–27 range can build the Java 21 target)
- POSIX shell with Bash, `curl`, and `lsof`
- Internet access only for the first dependency/wrapper resolution

Maven, Docker, PostgreSQL, Ollama, and AI models are not runtime prerequisites. Maven is provided by the wrapper.

## Project structure

```text
BackEnd/
├── pom.xml
├── mvnw, mvnw.cmd, .mvn/wrapper/
├── shared/common-contracts/
├── services/
│   ├── api-gateway/
│   ├── conversation-service/
│   └── intelligence-service/
├── scripts/ (including a shared compatible-JDK selector)
└── docs/
```

Each runnable module owns its application class, configuration, resources, tests, executable JAR, port, and lifecycle. The root project is an aggregator, not an application.

## Build and test

From `BackEnd`:

```bash
./scripts/check-environment.sh
./scripts/build.sh
./scripts/test.sh
```

The acceptance build is:

```bash
./mvnw clean verify
```

Tests use the `test` profile, isolated Spring contexts, and no fixed network ports or external systems.

## Local configuration

Defaults bind all services to loopback. To override them locally:

```bash
cp .env.example .env
```

Spring Boot does not load `.env` by itself. `scripts/start-local.sh` reads only an allowlisted `KEY=VALUE` format without evaluating it as shell code. Actual `.env` files are ignored by Git.

Profiles:

- `local` — explicitly selected by the startup script; permits only identity, health, and info endpoints.
- `test` — deterministic test settings with port `0`.
- `prod` — requires external bind/port values and permits no anonymous requests. It is a foundation, not a complete healthcare production security design.

## Run locally

Build first, then start all three independently packaged applications:

```bash
./scripts/build.sh
./scripts/start-local.sh
./scripts/check-services.sh
```

Logs and validated PID files are written under ignored `.runtime/`. The default heap limit is 256 MiB per service and can be adjusted with `LOCAL_JAVA_OPTS`.

Stop only the tracked project processes:

```bash
./scripts/stop-local.sh
```

## Services and endpoints

| Service | Port | Identity | Health | Info |
|---|---:|---|---|---|
| API Gateway | 8080 | `GET /api/v1/system/info` | `GET /actuator/health` | `GET /actuator/info` |
| Conversation Service | 8081 | `GET /internal/v1/system/info` | `GET /actuator/health` | `GET /actuator/info` |
| Intelligence Service | 8082 | `GET /internal/v1/system/info` | `GET /actuator/health` | `GET /actuator/info` |

Only `health` and `info` are exposed through Actuator. Health describes the running process and its currently configured components; it does not claim database, AI, or clinical readiness.

## Security defaults

The default and production configurations deny every anonymous request. Local/test profiles deliberately allow only the documented identity, health, and info GET endpoints. Services bind to `127.0.0.1` by default, CSRF protection is not globally disabled, no default user is created, and no credentials are embedded.

## Current limitations

Phase 01 intentionally has no gateway routes, service-to-service clients, database, persistence entities, migrations, screening logic, AI runtime, model responses, RAG, speech processing, frontend integration, full authentication, containers, or production observability. These belong to later phases and must be verified before being claimed.

## Roadmap

1. Project initialization and microservice architecture
2. Database and persistence architecture
3. Gateway and inter-service communication
4. AI infrastructure and Qwen integration
5. Production engineering and infrastructure
6. Complete testing, integration, and V0.1.0 release

See [V0.1 roadmap](docs/versions/V0.1-ROADMAP.md) and the [Phase 01 report](docs/versions/V0.1-PHASE-01.md).

# ADR-004: Dependency Version Baseline

- Status: Accepted
- Date: 2026-12-11

## Decision

Pin Java release 21, Spring Boot 4.0.10, Spring Cloud 2025.1.5, Spring AI BOM 2.0.3, Maven 3.10.2, and Maven Wrapper 3.3.4. The selected BOMs resolve Spring Framework 7.0.11, Gateway 5.0.5, Security 7.0.9, Jackson 3.1.8, JUnit Jupiter 6.0.3, and Mockito 5.20.0. Spring Cloud Gateway Server Web MVC is selected to stay on the servlet stack used by the two internal services.

Build plugin versions are centralized: Clean 3.5.0, Resources 3.5.0, Compiler 3.14.1, Surefire 3.5.4, JAR 3.5.1, Enforcer 3.6.2, and Spring Boot Maven Plugin 4.0.10.

The Java compiler uses `--release 21`. Maven Enforcer accepts JDK 21–27 and Maven 3.9.x–3.10.x; the wrapper supplies 3.10.2. Java 21 LTS remains the baseline even when a newer JDK produces the same release bytecode.

Spring AI is dependency-management alignment only and is not activated until Phase 04.

## Rationale

Spring Boot 4.0.10 is a stable maintenance release in the requested 4.0 generation. Spring Cloud 2025.1.5 officially supports Boot 4.0.x and 4.1.x. Spring AI 2.0.x officially supports Boot 4.0.x/4.1.x. Gateway 5.0 documents the `spring-cloud-starter-gateway-server-webmvc` starter for servlet runtimes. The project avoids snapshots, milestones, release candidates, dynamic ranges, and independently mixing newest framework lines.

## Primary references checked on 2026-12-11

- <https://docs.spring.io/spring-boot/>
- <https://spring.io/projects/spring-cloud/>
- <https://spring.io/blog/2026/11/20/spring-cloud-2025-1-5-has-been-released/>
- <https://docs.spring.io/spring-cloud-gateway/reference/5.0/spring-cloud-gateway-server-webmvc/starter.html>
- <https://docs.spring.io/spring-ai/reference/2.0/getting-started.html>
- <https://maven.apache.org/docs/history.html>
- <https://maven.apache.org/tools/wrapper/>

## Consequences

Upgrades require a deliberate compatibility review, full reactor verification, and ADR update. The BOMs centralize dependency alignment without adding runtime dependencies to the parent.

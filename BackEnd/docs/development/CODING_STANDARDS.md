# Coding Standards

- Target standard Java 21 without preview features.
- Prefer records for immutable DTOs, enums for controlled states, constructor injection, explicit validation, and small focused methods.
- Add `domain`, `application`, `api`, `infrastructure`, or `configuration` packages only when they contain meaningful code.
- Keep domain/application code independent from Spring, persistence vendors, and AI providers where practical.
- Never depend on another microservice's implementation module or share persistence entities.
- Keep controllers typed; avoid generic response maps, null returns, field injection, unnecessary inheritance, unused interfaces, and catch-and-ignore handling.
- Use Jakarta namespaces and supported Spring APIs.
- Externalize environment settings through typed configuration properties; never log secrets or sensitive/clinical content.
- Deny endpoints by default and expose only reviewed Actuator capabilities.
- Tests must be deterministic, use no patient data, fixed ports, database, model runtime, or external API.
- Use UTF-8, four-space Java/YAML/XML indentation, and semantic commit messages.

Suggested Phase 01 commit message: `feat(backend): initialize v0.1 microservice foundation`.

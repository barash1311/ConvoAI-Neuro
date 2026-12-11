# Local Setup

## Verify the machine

From `BackEnd`:

```bash
./scripts/check-environment.sh
```

Java 21 LTS is recommended. The build enforces JDK 21–27 and emits Java 21 bytecode. Docker and Ollama are reported only as optional; neither is started or required.

## Configure

Defaults need no file. For overrides, copy `.env.example` to `.env` and change only supported values. The startup script parses an allowlist and does not `source` or evaluate the file. Keep `.env` uncommitted.

`APP_ENV` must remain `local` when using `start-local.sh`. Production settings must be provided by a deployment environment, not this script.

## Build and run

```bash
./mvnw clean verify
./scripts/start-local.sh
./scripts/check-services.sh
```

Inspect `.runtime/<service>.log` when startup fails. PID files are tied to the expected executable JAR; the stop script refuses to terminate a mismatched process.

```bash
./scripts/stop-local.sh
```

## Individual startup

After packaging, any service can be run independently:

```bash
java -Xms64m -Xmx256m -jar services/api-gateway/target/api-gateway-0.1.0-SNAPSHOT.jar --spring.profiles.active=local
```

Use the corresponding JAR for another service. Its downstreams, database, and Ollama may remain stopped.

# ADR-001: Independently Runnable Services in a Maven Monorepo

- Status: Accepted
- Date: 2026-12-11

## Context

Conversation orchestration, edge policy, and AI inference have different responsibilities and likely evolve or scale differently. The project also needs low-cost local development and coordinated version governance.

## Decision

Use three independently runnable Spring Boot services in one Maven reactor plus a non-runnable contracts library. The root is an aggregator/parent only. Implementation modules never depend on each other; shared code is limited to stable technical wire contracts.

## Consequences

Each process can start, fail, deploy, and scale independently while one repository keeps build versions consistent. The trade-off is multiple processes and duplicated service-local configuration. Running them on one machine is acceptable; microservice boundaries do not mandate separate hosts.

Gateway routing, discovery, and inter-service calls are deferred until explicit Phase 03 contracts exist.

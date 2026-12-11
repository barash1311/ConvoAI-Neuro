# ADR-002: Database Portability and Service-Owned Data

- Status: Accepted for future persistence work
- Date: 2026-12-11

## Context

PostgreSQL is the likely initial relational store, but future deployments may evaluate MySQL, MariaDB, SQL Server, or Oracle. Portability cannot be achieved by changing only a connection URL.

## Decision

Future persistence will use domain repository ports, infrastructure adapters, Spring Data JPA, Hibernate ORM, Jakarta Persistence, derived repository methods, Specifications/Criteria, and Liquibase YAML migrations. Each stateful service will own credentials, entities, repositories, migrations, transactions, and a logical database.

Avoid embedded SQL in business services, hardcoded JDBC values, shared entities, cross-service joins, vendor ID functions, vendor data types, stored procedures, and native queries. Any unavoidable vendor feature must be isolated behind a replaceable adapter and documented and tested.

PostgreSQL-specific semantic retrieval such as pgvector must sit behind a dedicated retrieval abstraction.

## Consequences

This reduces vendor coupling but does not guarantee compatibility. Every claimed database needs migration and integration testing. Moving existing data remains an explicit migration project. Phase 01 includes no database dependencies or code.

# ADR-003: AI Model and Provider Independence

- Status: Accepted for future AI work
- Date: 2026-12-11

## Context

The planned initial local model is the original `qwen3:4b` through Ollama, but research may require fine-tuned Qwen variants or alternative local models. Provider types spread through application code would make comparison and replacement costly.

## Decision

Future AI functionality belongs to the Intelligence Service behind an application-level model gateway. Provider clients, request/response types, and model names remain inside infrastructure adapters. Application/domain contracts use provider-neutral structured data.

No paid AI APIs are part of the plan. Phase 01 imports only a Spring AI BOM for future version alignment; it adds no Spring AI, Ollama, or model runtime dependency and produces no fake model output.

## Consequences

Model changes and benchmarking can occur without rewriting conversational business logic. Adapter work and explicit capability testing are required for each provider/model combination.

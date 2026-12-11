# Service Boundaries

## Existing Phase 01 services

| Service | Owns now | May own later | Explicitly does not own now |
|---|---|---|---|
| API Gateway | external identity endpoint, edge security foundation, health | authentication enforcement, versioned routing, edge policies | downstream routes, business logic, clinical state |
| Conversation Service | internal identity, lifecycle and security foundation | interview sessions, responses, progression, language and interaction mode orchestration | persistence, questionnaires, clinical assessment, model inference |
| Intelligence Service | internal identity, lifecycle and security foundation | model gateway, prompts, structured outputs, evidence extraction and benchmarking | Ollama/Qwen integration, fake responses, assessment state |
| Common Contracts | service metadata record and reused technical paths | small, stable cross-service wire contracts | entities, repositories, business services, security, provider types |

## Proposed future boundaries

The following are candidates, not created services: Knowledge, Adaptive, Evidence, Assessment, Speech-to-Text, Text-to-Speech, Summary, Evaluation, and Audit services. Their possible responsibilities are respectively knowledge/RAG, question ranking, behavioural evidence state, uncertainty-aware screening assessment, transcription, synthesis, evidence-grounded reports, experiments/benchmarks, and traceability.

Creating one requires evidence of an independent lifecycle, ownership boundary, or scaling/deployment need. The eventual service count may be reduced or refined to control operational cost.

## Boundary rules

- Communicate through explicit versioned contracts, never another service's implementation module.
- Own data and transactions locally; never share persistence entities.
- Keep database- and AI-provider-specific types inside infrastructure adapters.
- Do not infer the availability of another service from the local process health.
- Do not represent research outputs as autonomous diagnoses.

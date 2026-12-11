# System Overview

ConvoAI-Neuro's long-term research goal is a knowledge-grounded adaptive conversational engine supporting clinician-assisted ASD and ADHD screening research. It is not an autonomous diagnosis system and Phase 01 processes no patient information.

## Intended evolution

The eventual system may combine expert-annotated questionnaires, research literature, guidelines, behavioural-domain knowledge, retrieval, dynamic question selection, contextual generation, evidence extraction, uncertainty modelling, multilingual speech, and clinician-facing summaries. These are roadmap intentions, not implemented capabilities.

The architecture separates conversation lifecycle concerns from model-provider concerns. Future domain capabilities should be introduced behind explicit service APIs and replaceable infrastructure adapters only when workload and ownership justify them.

## Phase 01 system

The current system consists of three lightweight processes:

- API Gateway: external-edge foundation and public service identity.
- Conversation Service: internal boundary reserved for future interview orchestration.
- Intelligence Service: internal boundary reserved for future AI/model adapters.

All three expose only identity and tightly scoped operational endpoints. They have no gateway routes, shared database, AI calls, or inter-service calls. They can coexist on one ARM64 or x86-64 development or pilot machine.

## Safety boundary

An `UP` health response means only that the process and configured Phase 01 components are healthy. It does not indicate clinical validity, model availability, database connectivity, diagnostic accuracy, or readiness for public healthcare deployment.

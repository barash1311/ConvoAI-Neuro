# ConvoAI-Neuro Frontend

Phase FE-01 is a self-contained Next.js frontend prototype. It uses fictional local fixtures and an in-memory reducer-backed session. No backend, API key, database, browser storage, microphone, speech recognition, or speech synthesis is used.

## Run locally

```bash
npm install
npm run dev
```

Useful checks:

```bash
npm run lint
npm run typecheck
npm run test
npm run build
```

The prototype resets on browser refresh. Only theme and other non-sensitive UI preferences are eligible for future persistence; questionnaire responses and onboarding information are intentionally not persisted.
